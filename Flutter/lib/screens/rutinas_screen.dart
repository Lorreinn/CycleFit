import 'dart:async';
import 'package:flutter/material.dart';
import '../models/rutina_model.dart';
import '../models/entrenamiento_model.dart';
import '../models/resumen_sesion_model.dart';
import '../services/Session_manager.dart';
import '../services/auth_service.dart';
import '../services/rutina_service.dart';
import '../services/entrenamiento_service.dart';
import '../utils/ciclo_simulado_helper.dart';
import 'progreso_ejercicio_screen.dart';

class rutinas_screen extends StatefulWidget {
  final Map<String, dynamic> usuarioDatos;

  const rutinas_screen({super.key, required this.usuarioDatos});

  @override
  State<rutinas_screen> createState() => _rutinas_screenState();
}

class _rutinas_screenState extends State<rutinas_screen> {
  final rutina_service _rutinaService = rutina_service();
  final entrenamiento_service _entrenamientoService = entrenamiento_service();
  final AuthService _authService = AuthService();
  int _userId = 0;

  List<rutina_model> _rutinasPlantilla = [];
  bool _cargandoPlantillas = true;

  // 🎯 Variables para controlar el entorno hormonal dinámico de hoy
  int _diaCicloHoy = 1;
  int _duracionCiclo = 28;
  String _faseActualHormonal = 'FOLICULAR'; // Valor inicial de respaldo

  // Estado de la Sesión Activa de Entrenamiento
  rutina_model? _rutinaActiva;
  bool _entrenamientoIniciado = false;

  // Controladores dinámicos para almacenar lo que edita la usuaria en caliente por cada set
  final Map<String, TextEditingController> _repsControllers = {};
  final Map<String, TextEditingController> _pesoControllers = {};
  final Map<String, bool> _setsCompletados = {};

  @override
  void initState() {
    super.initState();
    _cargarPlantillasUsuario();
  }

  Future<int> _obtenerUserId() async {
    try {
      // 1. Intentamos recuperar los datos desde el gestor de sesiones
      final manager = session_manager();
      final sesion = await manager.obtenerSesion();

      if (sesion != null) {
        // 2. Declaramos y asignamos idRaw localmente analizando ambas llaves posibles
        final idRaw = sesion['id'] ?? sesion['idUsuario'];

        if (idRaw != null) {
          return int.tryParse(idRaw.toString()) ?? 0;
        }
      }
    } catch (e) {
      print("❌ Error recuperando usuario desde el almacenamiento: $e");
    }

    return 0;
  }

  Future<void> _cargarPlantillasUsuario() async {
    try {
      setState(() => _cargandoPlantillas = true);

      Map<String, dynamic> datosUsuarioEfectivos = widget.usuarioDatos;
      var idRaw = datosUsuarioEfectivos['id'] ?? datosUsuarioEfectivos['idUsuario'];

      if (idRaw == null) {
        print("⚠️ widget.usuarioDatos vino vacío. Recuperando sesión desde session_manager...");
        final manager = session_manager();
        final sesionGuardada = await manager.obtenerSesion();
        if (sesionGuardada != null) {
          datosUsuarioEfectivos = sesionGuardada;
          idRaw = datosUsuarioEfectivos['id'] ?? datosUsuarioEfectivos['idUsuario'];
        }
      }

      if (idRaw == null) {
        print("⚠️ Alerta Crítica: No se encontró sesión activa ni ID. Usando ID por defecto: 1");
        idRaw = 1;
      }

      _userId = await _obtenerUserId();

      if (_userId == 0) {
        throw Exception("No se pudo recuperar el ID del usuario");
      }

      print("🚀 Realizando petición de plantillas para el Usuario ID: $_userId");

      final lista = await _rutinaService.obtenerRutinas(_userId);

      try {
        final datosFase =
        await _authService.obtenerFaseActual(_userId.toString());
        if (datosFase != null) {
          _diaCicloHoy = int.tryParse(datosFase['diaActual'].toString()) ?? 1;
        }

        _duracionCiclo = int.tryParse(datosUsuarioEfectivos['duracionCiclo'].toString()) ??
            int.tryParse(datosUsuarioEfectivos['duracion_ciclo'].toString()) ??
            int.tryParse(datosUsuarioEfectivos['duracion'].toString()) ?? 28;

        if (datosFase != null && datosFase['duracionCiclo'] != null) {
          _duracionCiclo = int.tryParse(datosFase['duracionCiclo'].toString()) ?? _duracionCiclo;
        }

        _faseActualHormonal = ciclo_simulado_helper.calcularFaseParaFecha(
          fechaObjetivo: DateTime.now(),
          diaCicloHoy: _diaCicloHoy,
          duracionCiclo: _duracionCiclo,
        );
        print("🧬 Entorno Hormonal de Rutinas: $_faseActualHormonal (Día $_diaCicloHoy de $_duracionCiclo)");
      } catch (e) {
        print("⚠️ Advertencia: No se pudo conectar con el servicio hormonal, aplicando valores base: $e");
      }

      setState(() {
        _rutinasPlantilla = lista;
        _cargandoPlantillas = false;
      });

    } catch (e) {
      print("❌ ERROR EN LA SOLICITUD DE RUTINAS: $e");
      setState(() { _cargandoPlantillas = false; });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No se pudieron cargar las plantillas: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _iniciarSesionEntrenamiento(rutina_model rutina) {
    _repsControllers.clear();
    _pesoControllers.clear();
    _setsCompletados.clear();

    for (int i = 0; i < rutina.ejercicios.length; i++) {
      final ej = rutina.ejercicios[i];
      for (int s = 1; s <= ej.series; s++) {
        String key = "${i}_$s";
        _repsControllers[key] = TextEditingController(text: ej.repeticiones.toString());
        _pesoControllers[key] = TextEditingController(text: ej.peso.toString());
        _setsCompletados[key] = false;
      }
    }

    setState(() {
      _rutinaActiva = rutina;
      _entrenamientoIniciado = true;
    });
  }

  Future<void> _registrarSerieAlVuelo(int ejIndex, int setNum) async {
    if (_rutinaActiva == null) return;
    String key = "${ejIndex}_$setNum";
    final ej = _rutinaActiva!.ejercicios[ejIndex];

    final repsReales = int.tryParse(_repsControllers[key]?.text ?? '') ?? ej.repeticiones;
    final pesoReal = double.tryParse(_pesoControllers[key]?.text ?? '') ?? ej.peso;

    final faseActualHormonal = _faseActualHormonal;

    // 💡 Deducimos el músculo analizando el texto del nombre del ejercicio de forma local
    String musculo = 'quads'; // Valor base por defecto
    String nombreLower = ej.nombreEjercicio.toLowerCase();

    if (nombreLower.contains('squat') || nombreLower.contains('prensa') || nombreLower.contains('quad') || nombreLower.contains('extens')) {
      musculo = 'quads';
    } else if (nombreLower.contains('glute') || nombreLower.contains('hip thrust') || nombreLower.contains('thrust') || nombreLower.contains('patada')) {
      musculo = 'glutes';
    } else if (nombreLower.contains('curl') && (nombreLower.contains('leg') || nombreLower.contains('femoral') || nombreLower.contains('hamstring') || nombreLower.contains('peso muerto'))) {
      musculo = 'hamstrings';
    } else if (nombreLower.contains('bench') || nombreLower.contains('press') || nombreLower.contains('chest') || nombreLower.contains('pecho') || nombreLower.contains('peck')) {
      musculo = 'pectorals';
    } else if (nombreLower.contains('bicep')) {
      musculo = 'biceps';
    } else if (nombreLower.contains('tricep')) {
      musculo = 'triceps';
    } else if (nombreLower.contains('abs') || nombreLower.contains('crunch') || nombreLower.contains('abdomen') || nombreLower.contains('abdom')) {
      musculo = 'abs';
    } else if (nombreLower.contains('row') || nombreLower.contains('lat') || nombreLower.contains('espalda') || nombreLower.contains('pull')) {
      musculo = 'lats';
    } else if (nombreLower.contains('calf') || nombreLower.contains('gemelo') || nombreLower.contains('talon')) {
      musculo = 'calves';
    }

    // Calculamos si es frontal o posterior automáticamente usando el método de entrenamiento_model
    bool esFrontal = entrenamiento_model.determinarEsFrontal(musculo);

    // Creamos el modelo para enviar la serie al backend con los datos ya procesados
    final nuevoSetRegistro = entrenamiento_model(
      idUsuario: _userId,
      idEjercicioExterno: ej.idEjercicioExterno,
      nombreEjercicio: ej.nombreEjercicio,
      idRutina: _rutinaActiva!.id,
      nombreRutina: _rutinaActiva!.nombre,
      series: setNum,
      repeticiones: repsReales,
      peso: pesoReal,
      faseCiclo: faseActualHormonal,
      fecha: DateTime.now(),
      musculoTrabajado: musculo,
      esFrontal: esFrontal,
    );

    setState(() => _setsCompletados[key] = true);

    bool guardado = await _entrenamientoService.guardarSerie(nuevoSetRegistro);
    if (!guardado && mounted) {
      setState(() => _setsCompletados[key] = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error de conexión al sincronizar la serie")),
      );
    }
  }

  Future<void> _finalizarRutinaCompleta() async {
    if (_rutinaActiva == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C))),
    );

    final resumen =
    await _entrenamientoService.finalizarRutina(
      _userId,
      _rutinaActiva!.id!,
    );

    if (mounted) Navigator.pop(context); // Cierra loading

    if (resumen != null && mounted) {
      _mostrarModalFeedbackHormonal(resumen);
    }

    setState(() {
      _entrenamientoIniciado = false;
      _rutinaActiva = null;
    });
  }

  void _mostrarModalFeedbackHormonal(ResumenSesion resumen) {
    Color colorMetrica = resumen.cambioFuerzaPromedio >= 0 ? Colors.green.shade700 : Colors.deepOrange.shade700;
    IconData iconoMetrica = resumen.cambioFuerzaPromedio >= 0 ? Icons.trending_up : Icons.trending_down;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Column(
            children: [
              Icon(Icons.stars, color: Color(0xFF9C27B0), size: 40),
              SizedBox(height: 8),
              Text(
                "¡Rutina Finalizada!",
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Fase Actual: ${resumen.faseCiclo}",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C), fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(iconoMetrica, color: colorMetrica, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    "${resumen.cambioFuerzaPromedio >= 0 ? '+' : ''}${resumen.cambioFuerzaPromedio}% Rendimiento",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorMetrica),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                resumen.mensajeInsight,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade800, height: 1.4),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A148C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("Entendido", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FC),
      appBar: AppBar(
        title: Text(
          _entrenamientoIniciado ? "Entrenamiento Activo" : "Mis Rutinas",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
      ),
      body: _entrenamientoIniciado ? _buildPantallaEntrenamientoActivo() : _buildListadoPlantillas(),
    );
  }

  // VISTA A: LISTADO DE PLANTILLAS FIJAS DISPONIBLES
  Widget _buildListadoPlantillas() {
    if (_cargandoPlantillas) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C)));
    }

    if (_rutinasPlantilla.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.fitness_center, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                "No tienes rutinas fijas guardadas",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                "Ve al buscador de ejercicios y usa el botón (+) para generar tu primera plantilla de entrenamiento.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _rutinasPlantilla.length,
      itemBuilder: (context, index) {
        final rutina = _rutinasPlantilla[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ExpansionTile(
            title: Text(rutina.nombre, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
            subtitle: Text("${rutina.ejercicios.length} Ejercicios registrados", style: const TextStyle(fontSize: 12)),
            leading: const Icon(Icons.assignment, color: Color(0xFF9C27B0)),
            children: [
              ...rutina.ejercicios.map((ej) => ListTile(
                dense: true,
                title: Text(ej.nombreEjercicio.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                subtitle: Text("${ej.series} Series x ${ej.repeticiones} Reps (${ej.peso} Kg)"),
                trailing: IconButton(
                  icon: const Icon(Icons.bar_chart, color: Color(0xFF9C27B0), size: 24),
                  tooltip: "Ver gráfica de progreso",
                  onPressed: () {
                    var idRaw = widget.usuarioDatos['id'] ?? widget.usuarioDatos['idUsuario'] ?? '1';
                    String usuarioIdDinamico = idRaw.toString();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProgresoEjercicioScreen(
                          idEjercicio: ej.idEjercicioExterno ?? "1",
                          nombreEjercicio: ej.nombreEjercicio,
                          idUsuario: usuarioIdDinamico,
                        ),
                      ),
                    );
                  },
                ),
              )),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9C27B0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.play_arrow, color: Colors.white),
                    label: const Text("Iniciar Entrenamiento de Hoy", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () => _iniciarSesionEntrenamiento(rutina),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // VISTA B: INTERFAZ DINÁMICA DE ENTRENAMIENTO CON CHECKBOXES POR SET
  Widget _buildPantallaEntrenamientoActivo() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: const Color(0xFF4A148C),
          padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _rutinaActiva!.nombre.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Entorno Hormonal: $_faseActualHormonal",
                      style: const TextStyle(color: Color(0xFFE1BEE7), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.stop, color: Colors.white, size: 16),
                label: const Text("Finalizar", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                onPressed: _finalizarRutinaCompleta,
              )
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _rutinaActiva!.ejercicios.length,
            itemBuilder: (context, ejIndex) {
              final ej = _rutinaActiva!.ejercicios[ejIndex];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ej.nombreEjercicio.toUpperCase(),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                      ),
                      const Divider(height: 16),

                      const Row(
                        children: [
                          Expanded(flex: 2, child: Text("SET", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
                          Expanded(flex: 3, child: Text("REPS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
                          Expanded(flex: 3, child: Text("KG", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
                          Expanded(flex: 2, child: Center(child: Text("HECHO", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)))),
                        ],
                      ),
                      const SizedBox(height: 6),

                      ...List.generate(ej.series, (index) {
                        int setNum = index + 1;
                        String key = "${ejIndex}_$setNum";
                        bool completado = _setsCompletados[key] ?? false;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: CircleAvatar(
                                  radius: 11,
                                  backgroundColor: completado ? const Color(0xFF4A148C) : Colors.grey.shade300,
                                  child: Text("$setNum", style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: TextField(
                                    controller: _repsControllers[key],
                                    enabled: !completado,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: _buildSetInputDecoration(),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: TextField(
                                    controller: _pesoControllers[key],
                                    enabled: !completado,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: _buildSetInputDecoration(),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Center(
                                  child: completado
                                      ? const Icon(Icons.check_circle, color: Colors.green, size: 24)
                                      : IconButton(
                                    icon: const Icon(Icons.check_box_outline_blank, color: Color(0xFF9C27B0), size: 24),
                                    onPressed: () => _registrarSerieAlVuelo(ejIndex, setNum),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      })
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  InputDecoration _buildSetInputDecoration() {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      filled: true,
      fillColor: const Color(0xFFFAF8FD),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: const Color(0xFF9C27B0).withOpacity(0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4A148C), width: 1),
      ),
    );
  }
}