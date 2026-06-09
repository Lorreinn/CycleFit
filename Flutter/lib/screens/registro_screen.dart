import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

/// Interfaz gráfica para el registro de nuevas usuarias en la plataforma.
///
/// Gestiona la recolección de credenciales tradicionales e información del perfil
/// ginecológico básico necesario para calibrar el algoritmo bio-deportivo de CycleFit.
class registro_screen extends StatefulWidget {
  /// Constructor básico de la pantalla de registro.
  const registro_screen({Key? key}) : super(key: key);

  @override
  State<registro_screen> createState() => _registro_screenState();
}

class _registro_screenState extends State<registro_screen> {
  //// Clave global de validación unívoca del widget [Form].
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto para capturar los inputs de la usuaria.
  final _nombreController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _duracionCicloController = TextEditingController();

  /// Almacena el timestamp del día de inicio de la última menstruación reportada.
  DateTime _fechaUltimoPeriodo = DateTime.now();

  /// Despliega el gestor nativo de fechas (`DatePicker`) del sistema operativo móvil.
  ///
  /// Bloquea la selección de fechas futuras restringiendo el `lastDate` al día actual.
  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? seleccionado = await showDatePicker(
      context: context,
      initialDate: _fechaUltimoPeriodo,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),// No pueden elegir una fecha futura
    );
    if (seleccionado != null && seleccionado != _fechaUltimoPeriodo) {
      setState(() {
        _fechaUltimoPeriodo = seleccionado;
      });
    }
  }
// Liberación estricta de controladores de memoria para mitigar fugas (Memory Leaks).
  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _duracionCicloController.dispose();
    super.dispose();
  }

  /// Genera un diseño unificado y corporativo para los inputs del formulario.
  ///
  /// Recibe una [etiqueta] descriptiva y un [icono] identificativo como parámetros de estilo.
  InputDecoration _estiloInput(String etiqueta, IconData icono) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: const TextStyle(color: Color(0xFF4A148C)),
      prefixIcon: Icon(icono, color: Colors.purple[300]),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.purple.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF9C27B0), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A148C)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.fitness_center, color: Colors.purple[700], size: 22),
            const SizedBox(width: 8),
            const Text(
              "CycleFit",
              style: TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [const SizedBox(width: 48)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [

                // === TARJETA BLANCA DEL FORMULARIO ===
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Crea tu cuenta",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                      ),
                      const SizedBox(height: 24),

                      // NOMBRE
                      TextFormField(
                        controller: _nombreController,
                        decoration: _estiloInput('Nombre', Icons.person_outline),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor, introduce tu nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // APELLIDOS
                      TextFormField(
                        controller: _apellidosController,
                        decoration: _estiloInput('Apellidos', Icons.person_outline),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor, introduce tus apellidos';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // EMAIL
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _estiloInput('Correo Electrónico', Icons.email_outlined),
                        validator: (value) {
                          if (value == null || !value.contains('@')) {
                            return 'Introduce un email válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // CONTRASEÑA
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _estiloInput('Contraseña', Icons.lock_outline),
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'La contraseña debe tener al menos 6 caracteres';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // DURACIÓN DEL CICLO
                      TextFormField(
                        controller: _duracionCicloController,
                        keyboardType: TextInputType.number,
                        decoration: _estiloInput('Duración media de tu ciclo (días)', Icons.calendar_today_outlined),
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null) {
                            return 'Introduce un número de días válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // SELECCIÓN DE FECHA DE ÚLTIMA REGLA
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.02),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.purple.withOpacity(0.05)),
                        ),
                        child: Row(
                          children: [
                            const Text("Última regla: ", style: TextStyle(fontSize: 15, color: Color(0xFF4A148C))),
                            Text(
                              "${_fechaUltimoPeriodo.toLocal()}".split(' ')[0],
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF9C27B0)),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => _seleccionarFecha(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple[50],
                                shadowColor: Colors.transparent,
                                foregroundColor: const Color(0xFF4A148C),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.date_range, size: 18),
                              label: const Text("Cambiar"),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // BOTÓN DE ENVÍO
                      Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            // 4. Disparar la validación automática
                            if (_formKey.currentState!.validate()) {
                              // Si todo está OK, empaquetamos el objeto Usuario
                              String fechaFormateada = "${_fechaUltimoPeriodo.toLocal()}".split(' ')[0];

                              Usuario nuevoUsuario = Usuario(
                                nombre: _nombreController.text,
                                apellidos: _apellidosController.text,
                                email: _emailController.text,
                                password: _passwordController.text,
                                duracionCiclo: int.parse(_duracionCicloController.text),
                                fechaUltimoPeriodo: fechaFormateada,
                              );
                              // Enviamos el objeto a nuestro servicio de internet
                              bool exito = await AuthService().registrar(nuevoUsuario);

                              if (exito) {
                                if (!mounted) return;
                                // Mostramos un mensaje emergente en el centro
                                showDialog(
                                  context: context,
                                  barrierDismissible: false, // Obliga a la usuaria a pulsar el botón
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      title: const Row(
                                        children: [
                                          Icon(Icons.check_circle, color: Colors.green),
                                          SizedBox(width: 10),
                                          Text("¡Enhorabuena!"),
                                        ],
                                      ),
                                      content: const Text("Tu cuenta de CycleFit ha sido creada correctamente. Pulsa continuar para iniciar sesión."),
                                      actions: [
                                        TextButton(
                                          child: const Text("Continuar"),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            // Reemplazamos la pantalla actual (registro) por la de Login.
                                            // Así nos aseguramos de que aterrice en el Login sí o sí.
                                            Navigator.of(context).pushReplacement(
                                                MaterialPageRoute(builder: (context) => const login_screen()),
                                            );
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                                //Error en el registro
                              } else {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Error al registrar en el servidor. Revisa los datos.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            "Finalizar Registro",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // === ACCESO AL LOGIN DESDE EL PIE DE PÁGINA ===
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    // Cierra la pantalla de registro y vuelve al Login
                    Navigator.pop(context);
                  },
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                      children: [
                        TextSpan(text: "¿Ya tienes cuenta? "),
                        TextSpan(
                          text: "Inicia sesión",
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
      ),
    );
  }
}