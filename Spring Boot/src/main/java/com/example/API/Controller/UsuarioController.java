package com.example.API.Controller;

import com.example.API.Entity.Usuario;
import com.example.API.Repositories.UsuarioRepository;
import com.example.API.DTO.FaseRespuestaDTO;
import com.example.API.Services.UsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/**
 * Controlador REST neurálgico del sistema. Maneja autenticación (Login/Registro),
 * algoritmos del ciclo menstrual de la usuaria y gestión integral de su perfil.
 */
@RestController
@RequestMapping("/api/usuarios")
@CrossOrigin(origins = "*")
public class UsuarioController {

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private UsuarioService UsuarioService;

    /**
     * POST: /api/usuarios/registrar
     * Procesa el alta de nuevas cuentas.
     * @param usuario Datos del formulario.
     * @return El usuario registrado (200 OK) o JSON explicativo (400 Bad Request) si el email está duplicado.
     */
    @PostMapping("/registrar")
    public ResponseEntity<?> registrarUsuario(@RequestBody Usuario usuario) {

        // Control de validación: Comprobar que no existan cuentas clonadas con el mismo correo electrónico
        if (usuarioRepository.findByEmail(usuario.getEmail()).isPresent()) {
            Map<String, String> respuesta = new HashMap<>();
            respuesta.put("error", "El email ya está registrado");
            return ResponseEntity.badRequest().body(respuesta);
        }

        // Guarda de forma persistente el registro en la base de datos relacional MySQL
        Usuario usuarioGuardado = usuarioRepository.save(usuario);
        return ResponseEntity.ok(usuarioGuardado);
    }

    /**
     * POST: /api/usuarios/login
     * Valida credenciales de acceso.
     * @param credenciales Mapa de datos crudos conteniendo {"email": "...", "password": "..."}
     * @return Datos del usuario (200 OK) o error de credenciales inválidas (401 Unauthorized).
     */
    @PostMapping("/login")
    public ResponseEntity<?> loginUsuario(@RequestBody Map<String, String> credenciales) {
        String email = credenciales.get("email");
        String password = credenciales.get("password");

        Optional<Usuario> usuarioOpt = usuarioRepository.findByEmail(email);

        if (usuarioOpt.isPresent() && usuarioOpt.get().getPassword().equals(password)) {

            // Login correcto: Devolvemos los datos del usuario (excepto la contraseña por seguridad)
            Usuario usuario = usuarioOpt.get();
            return ResponseEntity.ok(usuario);
        } else {

            // Login incorrecto. Retorna un objeto JSON estandarizado
            // para alertar en Flutter con un cuadro de diálogo
            Map<String, String> respuesta = new HashMap<>();
            respuesta.put("error", "Email o contraseña incorrectos");
            return ResponseEntity.status(401).body(respuesta);
        }
    }


    /**
     * GET: /api/usuarios/{id}/fase-actual
     * Se invoca por Flutter lo llama automáticamente al abrir el Dashboard para determinar
     * en qué fase hormonal se encuentra la usuaria  para renderizar los colores específicos de la fase
     * y los consejos.
     */
    @GetMapping("/{id}/fase-actual")
    public ResponseEntity<FaseRespuestaDTO> getFaseActual(@PathVariable Long id) {
        // Buscamos al usuario en la base de datos
        return usuarioRepository.findById(id)
                .map(usuario -> {
                    //Recuperamos la fase en la que se encuentra
                    FaseRespuestaDTO faseDto = UsuarioService.calcularFaseActualDinamica(usuario);
                    return ResponseEntity.ok(faseDto);
                })
                .orElse(ResponseEntity.notFound().build());// 404 si el ID enviado no coincide con ningún registro
    }
    /**
     * POST: /api/usuarios/{id}/registrar-periodo
     * Se invoca por Flutter cuando la usuaria pulsa el botón "Registrar Periodo".
     * Recibe un JSON en el cuerpo con la fecha elegida, ej: { "fecha": "2026-05-20" }
     */
    @PostMapping("/{id}/registrar-periodo")
    public ResponseEntity<?> registrarPeriodo(
            @PathVariable Long id,
            @RequestBody Map<String, String> payload) {

        try {
            // Validación de seguridad por si el JSON viene vacío
            if (!payload.containsKey("fecha") || payload.get("fecha").isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "La fecha es obligatoria"));
            }

            // Tarduce la fecha String que envía Flutter a un objeto LocalDate
            LocalDate fechaNueva = LocalDate.parse(payload.get("fecha"));

            // Se ejecuta el servicio para almacenar el periodo y recalcular la duración del ciclo
            UsuarioService.registrarNuevoPeriodo(id, fechaNueva);

            return ResponseEntity.ok().body(Map.of(
                    "status", "success",
                    "mensaje", "Historial de periodos actualizado y duración del ciclo recalculada con éxito."
            ));

        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(Map.of(
                    "error", "Error al procesar el registro del periodo: " + e.getMessage()
            ));
        }
    }

    /**
     * PUT: /api/usuarios/actualizar/{id}
     * Modifica datos del perfil.
     * Sincroniza la caché local de la aplicación en Flutter devolviendo los nuevos datos del objeto mutado.
     */
    @PutMapping("/actualizar/{id}")
    public ResponseEntity<?> actualizarPerfil(
            @PathVariable Long id,
            @RequestBody Map<String, String> payload) {
        try {
            // 1. Validaciones básicas de seguridad por si los campos vienen vacíos
            if (!payload.containsKey("email") || payload.get("email").trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "El campo correo electrónico es obligatorio"));
            }
            if (!payload.containsKey("password") || payload.get("password").isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "La contraseña no puede estar vacía"));
            }

            String nuevoEmail = payload.get("email").trim();
            String nuevaPassword = payload.get("password");

            // 2. Localización de la usuaria en la base de datos
            Optional<Usuario> usuarioOpt = usuarioRepository.findById(id);
            if (usuarioOpt.isEmpty()) {
                return ResponseEntity.status(404).body(Map.of("error", "Usuario no encontrado con ID: " + id));
            }

            Usuario usuario = usuarioOpt.get();

            // 3. Comprobar duplicidad si la usuaria ha cambiado su email
            if (!usuario.getEmail().equalsIgnoreCase(nuevoEmail)) {
                Optional<Usuario> emailExistente = usuarioRepository.findByEmail(nuevoEmail);
                if (emailExistente.isPresent()) {
                    return ResponseEntity.badRequest().body(Map.of("error", "Este correo electrónico ya está registrado en otra cuenta"));
                }
                usuario.setEmail(nuevoEmail);
            }

            // 4. Actualizar la contraseña en el objeto de persistencia
            // NOTA: Si en el futuro se utiliza BCrypt, usar: passwordEncoder.encode(nuevaPassword)
            usuario.setPassword(nuevaPassword);

            // 5. Guardar en la base de datos (MySQL)
            Usuario usuarioActualizado = usuarioRepository.save(usuario);

            // 6. Construir el mapa de respuesta con datos actualizados para sincronizar la caché local en Flutter sin necesidad de re-login
            Map<String, Object> respuesta = new HashMap<>();
            respuesta.put("status", "success");
            respuesta.put("idUsuario", usuarioActualizado.getId());
            respuesta.put("id", usuarioActualizado.getId());
            respuesta.put("nombre", usuarioActualizado.getNombre());
            respuesta.put("apellidos", usuarioActualizado.getApellidos());
            respuesta.put("email", usuarioActualizado.getEmail());
            respuesta.put("duracionCiclo", usuarioActualizado.getDuracionCiclo());
            respuesta.put("fechaUltimoPeriodo", usuarioActualizado.getFechaUltimoPeriodo() != null ? usuarioActualizado.getFechaUltimoPeriodo().toString() : "");

            return ResponseEntity.ok(respuesta);

        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(Map.of(
                    "error", "Error inesperado en el servidor al actualizar el perfil: " + e.getMessage()
            ));
        }
    }
}
