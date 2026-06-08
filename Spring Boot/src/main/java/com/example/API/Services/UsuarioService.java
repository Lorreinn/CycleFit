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

/**
 * Servicio encargado de gestionar el ciclo menstrual de las usuarias,
 * el registro de nuevos periodos y el cálculo predictivo y dinámico de las fases del ciclo.
 */
@Service
public class UsuarioService {

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PeriodoRepository periodoRepository;

    /**
     * Registra un nuevo periodo para la usuaria y recalcula la duración
     * real de su ciclo basándose en la diferencia de días con el periodo anterior.
     * @param usuarioId  Identificador del usuario.
     * @param fechaNueva Fecha de inicio del nuevo periodo menstrual.
     */
    @Transactional
    public void registrarNuevoPeriodo(Long usuarioId, LocalDate fechaNueva) {
        // Validamos la existencia del usuario en la base de datos
        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado con ID: " + usuarioId));

        // Obtenemos el historial completo de periodos de la usuaria
        List<Periodo> periodos = usuario.getHistorialPeriodos();

        if (periodos != null && !periodos.isEmpty()) {
            // Obtenemos la fecha del periodo inmediatamente anterior (el último registrado)
            LocalDate ultimoPeriodoFecha = periodos.get(periodos.size() - 1).getFechaInicio();

            // Calculamos los días exactos transcurridos entre el periodo anterior y el nuevo
            long diasDeDiferencia = ChronoUnit.DAYS.between(ultimoPeriodoFecha, fechaNueva);

            // Filtro de seguridad médica: un ciclo real saludable suele durar entre 21 y 45 días
            // Si cumple el rango, se asume como variación real y se adapta el ciclo de la usuaria.
            if (diasDeDiferencia >= 21 && diasDeDiferencia <= 45) {
                usuario.setDuracionCiclo((int) diasDeDiferencia); // Actualizamos la duración real
            }
        }

        // Creamos y guardamos el nuevo registro de periodo en el historial
        Periodo nuevoPeriodo = new Periodo(fechaNueva, usuario);
        periodoRepository.save(nuevoPeriodo);

        // Actualizamos de forma directa el campo de la última fecha registrada en la entidad Usuario
        usuario.setFechaUltimoPeriodo(fechaNueva);
        usuarioRepository.save(usuario);
    }

    /**
     * Calcula la fase actual del ciclo adaptándose al historial médico del usuario.
     * Asigna un estado hormonal (Fase) y una recomendación de entrenamiento deportiva.
     * @param usuario Objeto usuario que contiene sus configuraciones y el historial de periodos.
     * @return DTO (FaseRespuestaDTO) con la fase actual, el día del ciclo y el consejo del día.
     */
    public FaseRespuestaDTO calcularFaseActualDinamica(Usuario usuario) {
        List<Periodo> periodos = usuario.getHistorialPeriodos();
        LocalDate fechaUltimoPeriodoReal;

        // Si la lista está vacía (recién registrada), recurrimos a los datos iniciales
        if (periodos == null || periodos.isEmpty()) {
            if (usuario.getFechaUltimoPeriodo() != null) {
                fechaUltimoPeriodoReal = (usuario.getFechaUltimoPeriodo());
            } else {
                fechaUltimoPeriodoReal = LocalDate.now(); // Si no hay datos, inicia hoyo
            }
        } else {
            // La fecha de anclaje SIEMPRE será el último periodo que haya registrado con el botón
            fechaUltimoPeriodoReal = periodos.get(periodos.size() - 1).getFechaInicio();
        }

        LocalDate hoy = LocalDate.now();
        // Calculamos los días totales desde el último periodo hasta el día de hoy
        long diasTranscurridos = ChronoUnit.DAYS.between(fechaUltimoPeriodoReal, hoy);

        // Evitamos errores de lógica si el servidor tiene un desfase horario o se introduce una fecha futura por error
        if (diasTranscurridos < 0) diasTranscurridos = 0;

        // Establecemos la duración del ciclo: usamos su histórico adaptativo; si es 0, por defecto son 28 días
        int duracionCicloDinamica = usuario.getDuracionCiclo() > 0 ? usuario.getDuracionCiclo() : 28;
        // Obtenemos el día exacto en el que se encuentra dentro del ciclo actual usando el operador residuo (%)
        int diaActualDelCiclo = (int) (diasTranscurridos % duracionCicloDinamica) + 1;

        // Segmentación biológica de las fases y consejos de entrenamiento personalizados
        String fase;
        String consejo;

        if (diaActualDelCiclo <= 5) {
            fase = "MENSTRUAL";
            consejo = "Tu cuerpo se está reiniciando. Prioriza estiramientos, caminatas o yoga, entrenamientos suaves.";
        } else if (diaActualDelCiclo <= 13) {
            fase = "FOLICULAR";
            consejo = "Tus estrógenos están subbiendo. Ideal para entrenamientos de fuerza o cardio de alta intensidad.";
        } else if (diaActualDelCiclo <= 15) {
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