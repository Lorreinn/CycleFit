package com.example.API.Controller;

import com.example.API.Entity.Sintomas;
import com.example.API.Services.SintomasService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST que actúa como receptor y gestor del historial de sintomas.
 */
@RestController
@RequestMapping("/api/sintomas")
@CrossOrigin(origins = "*")
public class SintomasController {

    @Autowired
    private SintomasService service;

    /**
     * POST: /api/sintomas
     * Registra o actualiza la sintomatología del día para la usuaria.
     * @param registro Objeto 'Sintomas' mapeado desde el formato JSON de Flutter.
     * @return ResponseEntity con la entidad procesada (201 Created) o mensaje descriptivo del fallo (500).
     */
    @PostMapping
    public ResponseEntity<?> registrarSintomas(@RequestBody Sintomas registro) {
        try {
            // El servicio decide si realiza un 'INSERT' (nuevo día) o un 'UPDATE' (edición del mismo día)
            Sintomas guardado = service.guardarOActualizar(registro);
            return ResponseEntity.status(HttpStatus.CREATED).body(guardado);
        } catch (Exception e) {
            // Captura de errores para el log del cliente móvil
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("❌ Error al procesar el registro diario: " + e.getMessage());
        }
    }

    /**
     * GET: /api/sintomas/usuario/{idUsuario}
     * Recupera el historial completo de síntomas reportados por la usuaria.
     * @return Lista cronológica con el histórico sintomático (200 OK) o respuesta de error de servidor (500).
     */
    @GetMapping("/usuario/{idUsuario}")
    public ResponseEntity<List<Sintomas>> obtenerHistorial(@PathVariable Long idUsuario) {
        try {
            List<Sintomas> historial = service.obtenerHistorialPorUsuario(idUsuario);
            return ResponseEntity.ok(historial);
        } catch (Exception e) {

            return ResponseEntity.internalServerError().build();
        }
    }
}