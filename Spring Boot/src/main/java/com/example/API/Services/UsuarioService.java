//En esta clase creamos el metodo que registra el periodo nuevo cada vez que la usuaria hace click en el botón,
//Y el metodo que hace la prediccion del siguiente ciclo.

package com.example.API.Services;

import com.example.API.DTO.FaseRespuestaDTO;
import com.example.API.Entity.Periodo;
import com.example.API.Entity.Usuario;
import com.example.API.Repositories.UsuarioRepository;
import com.example.API.Repositories.PeriodoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;

@Service
public class UsuarioService {

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PeriodoRepository periodoRepository;

    /**
     * Registrar un nuevo periodo y recalcular automáticamente
     * la duración real del ciclo de la usuaria.
     */
    @Transactional
    public void registrarNuevoPeriodo(Long usuarioId, LocalDate fechaNueva) {
        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado con ID: " + usuarioId));

        List<Periodo> periodos = usuario.getHistorialPeriodos();

        if (periodos != null && !periodos.isEmpty()) {
            // Obtenemos la fecha del periodo inmediatamente anterior (el último registrado)
            LocalDate ultimoPeriodoFecha = periodos.get(periodos.size() - 1).getFechaInicio();

            // Calculamos los días exactos transcurridos entre el periodo anterior y el nuevo
            long diasDeDiferencia = ChronoUnit.DAYS.between(ultimoPeriodoFecha, fechaNueva);

            // Filtro de seguridad médica: un ciclo real saludable suele durar entre 21 y 45 días
            if (diasDeDiferencia >= 21 && diasDeDiferencia <= 45) {
                usuario.setDuracionCiclo((int) diasDeDiferencia); // Actualizamos la duración real
            }
        }

        // Creamos y guardamos el nuevo registro de periodo en el historial
        Periodo nuevoPeriodo = new Periodo(fechaNueva, usuario);
        periodoRepository.save(nuevoPeriodo);

        // Actualizamos también la fecha base de texto en caso de necesitarla
        usuario.setFechaUltimoPeriodo(fechaNueva);
        usuarioRepository.save(usuario);
    }

    /**
     * Calcular la fase actual del ciclo de forma dinámica adaptándose
     * a los datos del historial de periodos.
     */
    public FaseRespuestaDTO calcularFaseActualDinamica(Usuario usuario) {
        List<Periodo> periodos = usuario.getHistorialPeriodos();
        LocalDate fechaUltimoPeriodoReal;

        // Si la lista está vacía (recién registrada), recurrimos a los datos iniciales
        if (periodos == null || periodos.isEmpty()) {
            if (usuario.getFechaUltimoPeriodo() != null) {
                fechaUltimoPeriodoReal = (usuario.getFechaUltimoPeriodo());
            } else {
                fechaUltimoPeriodoReal = LocalDate.now(); // Salvaguarda si no hay ningún dato
            }
        } else {
            // La fecha de anclaje SIEMPRE será el último periodo que haya registrado con el botón
            fechaUltimoPeriodoReal = periodos.get(periodos.size() - 1).getFechaInicio();
        }

        LocalDate hoy = LocalDate.now();
        long diasTranscurridos = ChronoUnit.DAYS.between(fechaUltimoPeriodoReal, hoy);

        // Evitamos errores de lógica si el servidor tiene un desfase horario o se introduce una fecha futura por error
        if (diasTranscurridos < 0) diasTranscurridos = 0;

        // La duración del ciclo ya no es estática, se adapta al comportamiento del cuerpo
        int duracionCicloDinamica = usuario.getDuracionCiclo() > 0 ? usuario.getDuracionCiclo() : 28;
        int diaActualDelCiclo = (int) (diasTranscurridos % duracionCicloDinamica) + 1;

        // Segmentación biológica de las fases y consejos de entrenamiento
        String fase;
        String consejo;

        if (diaActualDelCiclo <= 5) {
            fase = "MENSTRUAL";
            consejo = "Tu cuerpo se está reiniciando. Prioriza estiramientos, caminatas o yoga, entrenamientos suaves.";
        } else if (diaActualDelCiclo <= 13) {
            fase = "FOLICULAR";
            consejo = "Tus estrógenos están subbiendo. Ideal para entrenamientos de fuerza o cardio de alta intensidad.";
        } else if (diaActualDelCiclo <= 15) {
            // 01/06/2026 🛠️ MODIFICADO: Cambiado de 16 a 15. Ahora la fase ovulatoria dura exactamente 2 días (Día 14 y Día 15)
            fase = "OVULATORIA";
            consejo = "Máximo pico de energía y potencia. Excelente día para buscar récords personales (PR) de fuerza o entrenamientos intensos.";
        } else {
            // Automáticamente a partir del día 16 entra la fase Lútea
            fase = "LUTEA";
            consejo = "La progesterona está dominando. Opta por cardio suave, pilates o entrenamientos de resistencia media.";
        }

        return new FaseRespuestaDTO(fase, diaActualDelCiclo, consejo);
    }
}