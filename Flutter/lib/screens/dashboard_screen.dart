import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../services/auth_service.dart';
import 'historial_calendario_screen.dart';
import 'home_screen.dart';
import 'rutinas_screen.dart';
import 'ejercicio_busqueda_screen.dart';
import 'estadistica_screen.dart';
import 'perfil_screen.dart';

/// Panel de control principal o Dashboard de la aplicación.
///
/// Centraliza y muestra la información del ciclo actual de la usuaria,
/// consejos personalizados y accesos directos al resto de funcionalidades.
class dashboard_screen extends StatefulWidget {
  /// Mapa clave-valor que contiene los datos del perfil de la usuaria actual
  final Map<String, dynamic> usuarioDatos;

  /// Inicializa el Dashboard inyectando los datos de la usuaria necesaria [usuarioDatos].
  const dashboard_screen({Key? key, required this.usuarioDatos}) : super(key: key);

  @override
  State<dashboard_screen> createState() => _dashboard_screenState();
}

class _dashboard_screenState extends State<dashboard_screen> {
  late String _usuarioId;
  late Future<Map<String, dynamic>> _faseActualFuture;
  late Future<Map<String, dynamic>> _ultimoInsightFuture;

  @override
  void initState() {
    super.initState();

    _usuarioId = (widget.usuarioDatos['id'] ??
        widget.usuarioDatos['idUsuario'] ??
        widget.usuarioDatos['id_usuario'] ??
        '').toString();

    _cargarDatosDashboard();
  }

  /// Dispara y asigna las peticiones asíncronas del backend para refrescar el Dashboard.
  void _cargarDatosDashboard() {
    _faseActualFuture = AuthService().obtenerFaseActual(_usuarioId).then((resultado) {
      return {'faseActual': resultado};
    });

    _ultimoInsightFuture = AuthService().obtenerUltimoInsight(_usuarioId);
  }

  /// Devuelve una lista de dos colores para generar un degradado dinámico según la [fase] de la usuaria.
  List<Color> _obtenerColoresFase(String fase) {
    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
      case 'MENSTRUACION': return [const Color(0xFF90CAF9), const Color(0xFF1E88E5)];
      case 'FOLICULAR': return [const Color(0xFF1E88E5), const Color(0xFF673AB7)];
      case 'OVULATORIA': return [const Color(0xFFFF4081), const Color(0xFFE91E63)];
      case 'LUTEA': return [const Color(0xFFFFB74D), const Color(0xFFF57C00)];
      default: return [const Color(0xFF673AB7), const Color(0xFF4A148C)];
    }
  }

  /// Formatea la cadena técnica de la [fase] proveniente del API en un título legible.
  String _formatearTextoFase(String fase) {
    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
      case 'MENSTRUACION': return "Fase Menstrual";
      case 'FOLICULAR': return "Fase Folicular";
      case 'OVULATORIA': return "Fase Ovulatoria";
      case 'LUTEA': return "Fase Lútea";
      default: return "Calculando ciclo...";
    }
  }

  /// Obtiene la fecha del sistema formateada (Ej: "Lunes, 12 de Enero").
  String _obtenerFechaActual() {
    final ahora = DateTime.now();
    const dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    const meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    return "${dias[ahora.weekday - 1]}, ${ahora.day} de ${meses[ahora.month - 1]}";
  }

  @override
  Widget build(BuildContext context) {
    String nombreUsuario = widget.usuarioDatos['nombre'] ?? 'Usuaria';

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _faseActualFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF673AB7)));
            }

            final datosContenedor = snapshot.data;
            final datosFase = datosContenedor?['faseActual'] ?? {
              "fase": "FOLICULAR",
              "diaActual": 1,
              "consejo": "No se pudo conectar con el servidor CycleFit."
            };

            String faseActual = datosFase['fase'] ?? 'FOLICULAR';
            int diaActual = datosFase['diaActual'] ?? 1;
            String consejoFase = datosFase['consejo'] ?? '';
            List<Color> coloresTarjeta = _obtenerColoresFase(faseActual);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ================= ENCABEZADO =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.fitness_center_rounded, color: Colors.deepPurple, size: 26),
                          SizedBox(width: 8),
                          Text(
                            'CycleFit',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.purpleAccent.withOpacity(0.15)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.calendar_month_rounded, color: Colors.deepPurple),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => historial_calendario_screen(usuarioDatos: widget.usuarioDatos),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ================= BIENVENIDA =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "¡Bienvenida, $nombreUsuario!",
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _obtenerFechaActual(),
                            style: TextStyle(color: Colors.purple[300], fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.purple.withOpacity(0.1)),
                        ),
                        // ====BOTON PERFIL=====
                        child: IconButton(
                          icon: const Icon(Icons.person_outline, color: Color(0xFF4A148C)),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => perfil_screen(usuarioDatos: widget.usuarioDatos),
                              ),
                            );
                            // Al regresar de gestionar el perfil, recargamos el dashboard por si se editó el nombre
                            _cargarDatosDashboard();
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ================= WIDGET CENTRAL (FASE) =================
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: coloresTarjeta),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: coloresTarjeta[1].withOpacity(0.25),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatearTextoFase(faseActual),
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "Día $diaActual",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Información de fase",
                          style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          consejoFase,
                          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ================= REGISTRAR PERIODO =================
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final DateTime? seleccionado = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2025),
                          lastDate: DateTime.now(),
                        );

                        if (seleccionado != null) {
                          String fechaISO = "${seleccionado.toLocal()}".split(' ')[0];
                          bool exito = await AuthService().enviarNuevoPeriodo(_usuarioId, fechaISO);

                          if (exito) {
                            setState(() {
                              _cargarDatosDashboard();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("¡Ciclo e historial recalculados!"), backgroundColor: Colors.green),
                            );
                          }
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: coloresTarjeta[1], width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        foregroundColor: const Color(0xFF4A148C),
                      ),
                      icon: const Icon(Icons.water_drop, color: Colors.redAccent, size: 20),
                      label: const Text("Registrar Periodo", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ================= INSIGHT CARD =================
                  FutureBuilder<Map<String, dynamic>>(
                    future: _ultimoInsightFuture,
                    builder: (context, insightSnapshot) {
                      if (insightSnapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          height: 100,
                          child: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
                        );
                      }

                      if (insightSnapshot.hasError) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.red.shade300, width: 1.5),
                          ),
                          child: Text("Error al cargar insights:\n${insightSnapshot.error}", style: const TextStyle(fontSize: 12, color: Colors.red)),
                        );
                      }

                      if (!insightSnapshot.hasData || insightSnapshot.data == null || insightSnapshot.data!.isEmpty) {
                        return _buildInsightPlaceholder(coloresTarjeta[1]);
                      }

                      final datos = insightSnapshot.data!;

                      if (datos['mensajeInsight'] == null || datos['mensajeInsight'].toString().trim().isEmpty) {
                        return _buildInsightPlaceholder(coloresTarjeta[1]);
                      }

                      return _buildInsightCardDashboard(datos, coloresTarjeta[1]);
                    },
                  ),
                  const SizedBox(height: 24),

                  // ================= PANEL DE CONTROL =================
                  const Text(
                    "Panel de Control",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      //======RUTINAS======
                      Expanded(
                        child: _buildMenuColumnCard(
                          icono: Icons.add_circle_outline_rounded,
                          titulo: "Registrar\nRutina",
                          colorIcono: coloresTarjeta[1],
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => rutinas_screen(usuarioDatos: widget.usuarioDatos)),
                            );
                            await Future.delayed(const Duration(milliseconds: 800));
                            setState(() {
                              _cargarDatosDashboard();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      //=====Estadisticas======
                      Expanded(
                        child: _buildMenuColumnCard(
                          icono: Icons.analytics_outlined,
                          titulo: "Ver\nProgreso",
                          colorIcono: Colors.indigo.shade600,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => estadistica_screen(
                                  usuarioId: _usuarioId,
                                  coloresFase: coloresTarjeta,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      //========Busqueda ejercicios========
                      Expanded(
                        child: _buildMenuColumnCard(
                          icono: Icons.search_rounded,
                          titulo: "Explorar\nEjercicios",
                          colorIcono: Colors.teal.shade600,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ejercicio_busqueda_screen(usuarioDatos: widget.usuarioDatos),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }


  Widget _buildInsightPlaceholder(Color colorFase) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorFase.withOpacity(0.12), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.insights_rounded, color: colorFase.withOpacity(0.4), size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Análisis Bio-Deportivo",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C), fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  "Registra entrenamientos para sincronizar las métricas de fuerza con tu ciclo menstrual.",
                  style: TextStyle(color: Colors.grey[500], fontSize: 12, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuColumnCard({
    required IconData icono,
    required String titulo,
    required Color colorIcono,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.purple.withOpacity(0.06), width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: colorIcono.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorIcono.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, color: colorIcono, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                titulo,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C), fontSize: 11.5, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCardDashboard(Map<String, dynamic> datos, Color colorFase) {
    final double cambioGlobal = double.tryParse(datos['cambioPromedioGlobal'].toString()) ?? 0.0;
    final String mensaje = datos['mensajeInsight'] ?? '';
    final String faseEntrenamiento = (datos['faseNormalizada'] ?? '').toString();

    final bool esNegativo = cambioGlobal < 0;
    final Color colorRendimiento = esNegativo ? Colors.orange.shade700 : Colors.green.shade700;
    final IconData iconoRendimiento = esNegativo ? Icons.trending_down_rounded : Icons.trending_up_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorFase.withOpacity(0.12), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: colorFase, size: 18),
                  const SizedBox(width: 6),
                  const Text(
                    "Último Análisis Bio-Deportivo",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12, letterSpacing: 0.3),
                  ),
                ],
              ),
              if (faseEntrenamiento.isNotEmpty && cambioGlobal != 0.0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorRendimiento.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(iconoRendimiento, color: colorRendimiento, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        "${cambioGlobal > 0 ? '+' : ''}$cambioGlobal%",
                        style: TextStyle(color: colorRendimiento, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mensaje,
            style: const TextStyle(fontSize: 14, color: Color(0xFF4A148C), height: 1.45, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}