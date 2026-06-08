package com.example.API.Controller;


import com.example.API.Entity.Rutina;
import com.example.API.Entity.RutinaEjercicio;
import com.example.API.Repositories.RutinaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST encargado de gestionar las plantillas fijas y recuperarlas.
 */
@RestController
@RequestMapping("/api/rutinas")
@CrossOrigin(origins = "*")
public class RutinaController {

    @Autowired
    private RutinaRepository rutinaRepository;

    /**
     * POST: /api/rutinas
     * Guarda de forma permanente una rutina estructurada con sus respectivos ejercicios vinculados.
     * Realiza un guardado en cascada automático.
     * @param rutina Modelo de datos que contiene la colección de ejercicios proveniente de Flutter.
     */
    @PostMapping
    public ResponseEntity<Rutina> crearRutina(@RequestBody Rutina rutina) {
        try {
            // IMPORTANTE Aseguramos el Mapeo y enlace bidireccional en memoria antes de la persistencia,
            //asegurando que cada objeto 'RutinaEjercicio' conozca el ID de la 'Rutina' padre al guardarse en cascada.
            if (rutina.getEjercicios() != null) {
                for (RutinaEjercicio ej : rutina.getEjercicios()) {
                    ej.setRutina(rutina);
                }
            }
            // Guarda la entidad raíz y sus dependencias de forma atómica
            Rutina nuevaRutina = rutinaRepository.save(rutina);
            return new ResponseEntity<>(nuevaRutina, HttpStatus.CREATED);
        } catch (Exception e) {
            // Ante cualquier fallo de persistencia o datos, retorna error interno de servidor (500)
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }

    /**
     * GET: /api/rutinas/usuario/{idUsuario}
     * Recupera todas las rutinas de entrenamiento guardadas y diseñadas por una usuaria.
     * @return Lista de rutinas (200 OK) o estado sin contenido (204 No Content).
     */
    @GetMapping("/usuario/{idUsuario}")
    public ResponseEntity<List<Rutina>> obtenerRutinasUsuario(@PathVariable Long idUsuario) {
        List<Rutina> rutinas = rutinaRepository.findByIdUsuario(idUsuario);
        if (rutinas.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        }
        return new ResponseEntity<>(rutinas, HttpStatus.OK);
    }
}