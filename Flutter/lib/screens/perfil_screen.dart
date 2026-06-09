import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../services/auth_service.dart';

/// Pantalla encargada de la visualización y edición del perfil del usuario.
///
/// Proporciona un formulario para actualizar datos sensibles como correo o contraseña.
class perfil_screen extends StatefulWidget {
  final Map<String, dynamic> usuarioDatos;
  /// Diccionario con los datos que definen al usuario actual en sesión.
  const perfil_screen({super.key, required this.usuarioDatos});

  /// Constructor requerido que recibe las propiedades iniciales del usuario.
  @override
  State<perfil_screen> createState() => _perfil_screenState();
}

class _perfil_screenState extends State<perfil_screen> {
  final session_manager _sessionManager = session_manager();
  final AuthService _authService = AuthService();

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  bool _cargando = false;
  bool _ocultarPassword = true;
  late int _usuarioId;

  @override
  void initState() {
    super.initState();
    // Extraemos el ID y el Email inicial de la sesión activa
    _usuarioId = widget.usuarioDatos['id'] ?? widget.usuarioDatos['idUsuario'] ?? 0;
    _emailController = TextEditingController(text: widget.usuarioDatos['email'] ?? '');
    // La contraseña habitualmente no se descarga del backend por seguridad, se deja vacía para escribir una nueva
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Gestiona la llamada asíncrona a servicios para guardar de forma permanente
  /// los cambios del perfil, validando el formulario previamente.
  void _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    final resultado = await _authService.actualizarPerfil(
      _usuarioId,
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    setState(() => _cargando = false);

    if (resultado != null) {
      //Actualizamos los datos almacenados localmente en la sesión activa
      await _sessionManager.guardarSesion(resultado);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Perfil actualizado con éxito! 🎉"),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al actualizar el perfil. Inténtalo de nuevo."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // Lógica para borrar los datos locales y redirigir al Login
  void _cerrarSesion() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás segura de que deseas salir de tu cuenta?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63)),
            onPressed: () async {
              Navigator.pop(context); // Cerrar el diálogo
              await _sessionManager.cerrarSesion(); // Limpia SharedPreferences

              // Redirige al login eliminando todo el historial de navegación previo
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            child: const Text("Salir", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MI PERFIL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF4A148C),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado estético del perfil
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: const Color(0xFF9C27B0).withOpacity(0.1),
                      child: const Icon(Icons.person, size: 50, color: Color(0xFF4A148C)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${widget.usuarioDatos['nombre'] ?? 'Usuaria'} ${widget.usuarioDatos['apellidos'] ?? ''}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Text("Gestión de credenciales de acceso", style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              const Text("Correo Electrónico", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF9C27B0)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: "tuemail@ejemplo.com",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return "El correo es obligatorio";
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return "Introduce un correo válido";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text("Nueva Contraseña", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: _ocultarPassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF9C27B0)),
                  suffixIcon: IconButton(
                    icon: Icon(_ocultarPassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                    onPressed: () => setState(() => _ocultarPassword = !_ocultarPassword),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: "Escribe tu nueva contraseña",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "La contraseña no puede estar vacía";
                  if (value.length < 6) return "Debe tener al menos 6 caracteres";
                  return null;
                },
              ),
              const SizedBox(height: 35),

              // Botón Guardar Cambios
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A148C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _cargando ? null : _guardarCambios,
                  child: _cargando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("GUARDAR CAMBIOS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),

              // Botón Cerrar Sesión
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE91E63), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _cerrarSesion,
                  icon: const Icon(Icons.logout, color: Color(0xFFE91E63)),
                  label: const Text("CERRAR SESIÓN", style: TextStyle(color: Color(0xFFE91E63), fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}