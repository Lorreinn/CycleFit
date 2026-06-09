import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_manager.dart';
import 'dashboard_screen.dart';
import 'registro_screen.dart';

/// Vista para el manejo de inicio de sesión de las usuarias.
///
/// Permite capturar las credenciales mediante un formulario validado
/// y otorga acceso guiando a la usuaria hacia el [dashboard_screen].
class login_screen extends StatefulWidget {
  /// Constructor básico para inicializar la pantalla de Login.
  const login_screen({Key? key}) : super(key: key);

  @override
  State<login_screen> createState() => _login_screenState();
}

class _login_screenState extends State<login_screen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Retorna un objeto [InputDecoration] con un estilo visual personalizado.
  ///
  /// * [hint]: El texto de sugerencia o marcador de posición.
  /// * [icono]: El ícono representativo al inicio del campo de texto.
  InputDecoration _estiloInput(String hint, IconData icono) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icono, color: Colors.grey[400], size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF9C27B0), width: 1.5),
      ),
    );
  }

  /// Construye la interfaz gráfica y el árbol de widgets.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF), // Fondo lavanda suave
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, color: Colors.purple[700], size: 22),
            const SizedBox(width: 8),
            const Text("CycleFit", style: TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [const SizedBox(width: 48)],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // TARJETA DE LOGIN
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Bienvenida de nuevo",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Ingresa tus datos para continuar",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      const SizedBox(height: 40),

                      // CAMPO EMAIL
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Email", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        decoration: _estiloInput("tu@email.com", Icons.email_outlined),
                      ),

                      const SizedBox(height: 24),

                      // CAMPO CONTRASEÑA
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Contraseña", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _estiloInput("••••••••", Icons.lock_outline),
                      ),

                      const SizedBox(height: 40),

                      // BOTÓN INICIAR SESIÓN
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(colors: [Color(0xFF9C27B0), Color(0xFFE91E63)]),
                          boxShadow: [
                            BoxShadow(color: Colors.pink.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              var data = await AuthService().login(_emailController.text, _passwordController.text);
                              if (data != null) {
                                // 2. Guardamos la sesión en el dispositivo antes de navegar
                                await session_manager().guardarSesion(data);

                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Bienvenida!")));

                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => dashboard_screen(usuarioDatos: data),
                                  ),
                                );
                              }else{
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("La contraseña o el email inroducido no son correctos")));
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text("Iniciar sesión", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const registro_screen()),
                  );
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                    children: [
                      TextSpan(text: "¿No tienes cuenta? "),
                      TextSpan(
                        text: "Regístrate",
                        style: TextStyle(color: Color(0xFF9C27B0), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}