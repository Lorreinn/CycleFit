package com.example.API;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.HashMap;
import java.util.Map;

@RestController
public class ControladorPrueba {

    @GetMapping("/api/prueba")
    public Map<String, String> obtenerPrueba() {
        Map<String, String> respuesta = new HashMap<>();
        respuesta.put("estado", "Conectado");
        respuesta.put("mensaje", "El backend de CycleFit funciona perfectamente");
        return respuesta;
    }
}
