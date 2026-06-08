package com.example.API.Controller;

import com.example.API.DTO.InformeRendimientoDTO;
import com.example.API.DTO.ProgresoEjercicioDTO;
import com.example.API.DTO.ProgresoSerieDTO;
import com.example.API.DTO.ResumenSesionDTO;
import com.example.API.Services.InformeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Controlador REST enfocado en la analítica, reportes y métricas de rendimiento.
 * Transmite datos procesados en "caliente" y listados estadísticos para gráficos en Flutter.
 */
@RestController
@RequestMapping("/api/informes")
@CrossOrigin(origins = "*")
public class InformeController {

    @Autowired
    private InformeService informeService;

    /**
     * GET: /api/informes/fuerza-ciclo/usuario/{idUsuario}
     * Obtiene un informe estructurado que cruza el rendimiento de fuerza con los ciclos.
     * @param idUsuario ID de la usuaria.
     * @return Lista de DTOs de rendimiento (200 OK) o 204 No Content.
     */
    @GetMapping("/fuerza-ciclo/usuario/{idUsuario}")
    public ResponseEntity<List<InformeRendimientoDTO>> obtenerInformeFuerzaCiclo(@PathVariable Long idUsuario) {
        List<InformeRendimientoDTO> informe = informeService.generarInformeFuerza(idUsuario);
        if (informe.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        }
        return new ResponseEntity<>(informe, HttpStatus.OK);
    }

    /**
     * GET: /api/informes/resumen-cierre/usuario/{idUsuario}/rutina/{idRutina}
     * Endpoint parametrizado para calcular de forma inmediata el resumen al finalizar una rutina activa.
     * Se usa un método GET por optimización de cálculo rápido sobre estados cargados en caché
     * @return Objeto DTO con las estadísticas finales consolidadas de la sesión (200 OK).
     */
    @GetMapping("/resumen-cierre/usuario/{idUsuario}/rutina/{idRutina}")
    public ResponseEntity<ResumenSesionDTO> obtenerResumenCierreRutina(
            @PathVariable Long idUsuario,
            @PathVariable Long idRutina) {

        ResumenSesionDTO resumen = informeService.finalizarYCalcularResumenSesion(idUsuario, idRutina);
        return new ResponseEntity<>(resumen, HttpStatus.OK);
    }

    /**
     * GET: /api/informes/ejercicio/{idEjercicioExterno}/usuario/{idUsuario}
     * Recupera la progresión de un único ejercicio en específico ordenado por fechas.
     * Para mostrar el gráfico evolutivo de rendimiento de un ejercicio particular.
     */
    @GetMapping("/ejercicio/{idEjercicioExterno}/usuario/{idUsuario}")
    public ResponseEntity<List<ProgresoEjercicioDTO>> obtenerProgresoEjercicio(
            @PathVariable String idEjercicioExterno,
            @PathVariable Long idUsuario) {

        List<ProgresoEjercicioDTO> progreso = informeService.obtenerProgresoEjercicio(idUsuario, idEjercicioExterno);
        if (progreso.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        }
        return new ResponseEntity<>(progreso, HttpStatus.OK);
    }

    /**
     * GET: /api/informes/fuerza-ciclo/usuario/{idUsuario}/grafica?mes=6
     * Devuelve los datos globales estructurados en mapas clave-valor para un mes específico.
     * Nota: Se añadió el segmento "/grafica" a la ruta para evitar ambigüedades en el enrutamiento de Spring.
     * @param mes Parámetro URL de consulta (?mes=X) para filtrar los resultados del calendario.
     */
    @GetMapping("/fuerza-ciclo/usuario/{idUsuario}/grafica")
        public ResponseEntity<List<Map<String, Object>>> obtenerDatosGrafica(
                @PathVariable Long idUsuario,
                @RequestParam int mes) {

            List<Map<String, Object>> datos = informeService.obtenerDatosGraficaPorMes(idUsuario, mes);
            return ResponseEntity.ok(datos);
        }

    /**
     * GET: /api/informes/ultimo-resumen/usuario/{idUsuario}
     * Endpoint global utilizado para el Dashboard de inicio de la aplicación.
     * Calcula dinámicamente y en caliente las estadísticas calculadas en el último entrenamiento completado.
     */
    @GetMapping("/ultimo-resumen/usuario/{idUsuario}")
    public ResponseEntity<ResumenSesionDTO> obtenerUltimoResumenGeneral(@PathVariable Long idUsuario) {
        ResumenSesionDTO resumen = informeService.obtenerUltimoResumenGeneral(idUsuario);
        return new ResponseEntity<>(resumen, HttpStatus.OK);
    }

    /**
     * GET: /api/informes/estado-muscular/usuario/{idUsuario}
     * Endpoint global que calcula el nivel de fatiga/recuperación por grupo muscular.
     * Nota: Siempre devuelve un estado 200 OK con una lista (así esté vacía) para prevenir excepciones de
     * mapeo en la interfaz visual de Flutter.
     */
    @GetMapping("/estado-muscular/usuario/{idUsuario}")
    public ResponseEntity<List<Map<String, Object>>> obtenerEstadoMuscular(@PathVariable Long idUsuario) {
        List<Map<String, Object>> estadoMuscular = informeService.obtenerEstadoMuscular(idUsuario);

        // Devolvemos siempre OK (200) con la lista (vacía o llena) para que Flutter no falle
        return new ResponseEntity<>(estadoMuscular, HttpStatus.OK);
    }
}

