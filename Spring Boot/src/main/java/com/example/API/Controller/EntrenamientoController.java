package com.example.API.Controller;

import com.example.API.Entity.Entrenamiento;
import com.example.API.Repositories.EntrenamientoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Controlador REST para la gestión de entrenamientos y series de ejercicios.
 * Permite almacenar y consultar el historial físico de las usuarias.
 */

@RestController
@RequestMapping("/api/entrenamientos")
@CrossOrigin(origins = "*") // Permite llamadas desde Flutter
public class EntrenamientoController {

    @Autowired
    private EntrenamientoRepository entrenamientoRepository;

    /**
     * POST: /api/entrenamientos
     * Registra una nueva serie o entrenamiento en la base de datos.
     * @param entrenamiento Objeto mapeado desde el JSON del cuerpo de la petición de Flutter
     * @return ResponseEntity con el objeto guardado (201 Created) o mapa con detalles del error (500).
     */

    @PostMapping

    public ResponseEntity<?> guardarSerie(@RequestBody Entrenamiento entrenamiento) {
        try {
            Entrenamiento nuevoEntrenamiento = entrenamientoRepository.save(entrenamiento);
            // Persiste el entrenamiento/serie enviado en la base de datos
            return new ResponseEntity<>(nuevoEntrenamiento, HttpStatus.CREATED);
        } catch (Exception e) {
            // Estructura una respuesta JSON en caso de fallo para que Flutter la maneje
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("error", "No se pudo guardar la serie");
            errorResponse.put("detalles", e.getMessage());

            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }

    /**
     * GET: /api/entrenamientos/usuario/{idUsuario}
     * Recupera todo el historial de entrenamientos de una usuaria ordenados de manera cronológica descendente.
     * @param idUsuario Identificador único de la usuaria.
     * @return Lista de entrenamientos (200 OK) o respuesta vacía (204 No Content).
     */

    @GetMapping("/usuario/{idUsuario}")
    // Ejecuta la consulta personalizada del repositorio ordenando por fecha de la más reciente a la más antigua
    public ResponseEntity<List<Entrenamiento>> obtenerHistorialUsuario(@PathVariable Long idUsuario) {
        List<Entrenamiento> historial = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario);
        // Si no existen registros, se envía un 204. Flutter lo interpretará como conexión exitosa pero sin datos para pintar.
        if (historial.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT); // 204 si está vacío, pero la conexión fue exitosa
        }
        // Si hay datos, retorna la lista con un código HTTP 200 OK
        return new ResponseEntity<>(historial, HttpStatus.OK);
    }
}