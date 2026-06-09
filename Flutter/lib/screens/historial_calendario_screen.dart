import 'package:flutter/material.dart';
import '../models/entrenamiento_model.dart';
import '../models/sintomas_model.dart';
import '../services/entrenamiento_service.dart';
import '../services/auth_service.dart';
import '../services/sintomas_service.dart';
import '../utils/ciclo_simulado_helper.dart';
import '../widget/modal_registro_sintomas.dart';

/// Interfaz unificada en formato de calendario para supervisar el histórico deportivo y clínico.
///
/// Permite emparejar de manera interactiva los días calendario con entrenamientos completados
/// y síntomas registrados.
class historial_calendario_screen extends StatefulWidget {
  /// Información del contexto del usuario.
  final Map<String, dynamic> usuarioDatos;
  /// Constructor con el mapa del usuario inyectado de forma obligatoria.
  const historial_calendario_screen({super.key, required this.usuarioDatos});

  @override
  State<historial_calendario_screen> createState() => _historial_calendario_screenState();
}

class _historial_calendario_screenState extends State<historial_calendario_screen> {
  final entrenamiento_service _entrenamientoService = entrenamiento_service();
  final AuthService _authService = AuthService();
  final sintomas_service _sintomasService = sintomas_service(); // Instanciamos síntomas

  List<entrenamiento_model> _todoElHistorial = [];
  List<sintomas_model> _todoElHistorialSintomas = []; // Lista para guardar síntomas de la BD
  bool _cargandoDatos = true;

  int _diaCicloHoy = 1;
  int _duracionCiclo = 28;

  DateTime _mesActual = DateTime.now();
  DateTime _diaSeleccionado = DateTime.now();

  @override
  void initState() {
    super.initState();
    _cargarDatosCompletos();
  }

  /// Metodo modular asíncrono centralizado que coordina la carga paralela de entrenamientos,
  /// síntomas y la duración del ciclo a través de múltiples servicios.
  Future<void> _cargarDatosCompletos() async {
    try {
      setState(() => _cargandoDatos = true);
      int userId = int.parse(widget.usuarioDatos['id'].toString());

      // 1. Cargamos entrenamientos
      final listaEntrenamientos = await _entrenamientoService.obtenerHistorial(userId);

      // 2. Cargamos síntomas históricos
      final listaSintomas = await _sintomasService.obtenerHistorial(userId.toString());

      // 3. Cargamos datos metabólicos/hormonales de la usuaria
      final datosFase = await _authService.obtenerFaseActual(userId.toString());
      if (datosFase != null) {
        _diaCicloHoy = int.tryParse(datosFase['diaActual'].toString()) ?? 1;
      }

      int duracionUsuario = int.tryParse(widget.usuarioDatos['duracionCiclo'].toString()) ??
          int.tryParse(widget.usuarioDatos['duracion_ciclo'].toString()) ??
          int.tryParse(widget.usuarioDatos['duracion'].toString()) ?? 28;

      if (datosFase != null && datosFase['duracionCiclo'] != null) {
        duracionUsuario = int.tryParse(datosFase['duracionCiclo'].toString()) ?? duracionUsuario;
      }

      setState(() {
        _todoElHistorial = listaEntrenamientos;
        _todoElHistorialSintomas = listaSintomas;
        _duracionCiclo = duracionUsuario;
        _cargandoDatos = false;
      });
    } catch (e) {
      print("Error cargando la unificación de datos: $e");
      setState(() => _cargandoDatos = false);
    }
  }

  /// Filtra en memoria la colección completa para retornar únicamente las sesiones efectuadas en la [fecha] provista.
  List<entrenamiento_model> _obtenerEntrenamientosPorDia(DateTime fecha) {
    return _todoElHistorial.where((e) {
      if (e.fecha == null) return false;
      return e.fecha!.year == fecha.year && e.fecha!.month == fecha.month && e.fecha!.day == fecha.day;
    }).toList();
  }

  /// Función auxiliar interna para escanear y localizar un [sintomas_model] coincidente con la [fecha] especificada.
  sintomas_model? _obtenerSintomasPorDia(DateTime fecha) {
    for (var s in _todoElHistorialSintomas) {
      if (s.fecha.year == fecha.year && s.fecha.month == fecha.month && s.fecha.day == fecha.day) {
        return s;
      }
    }
    return null;
  }

  /// Devuelve una paleta de degradado de dos colores conforme a la [fase] biológica indicada.)
  List<Color> _obtenerColorsFase(String fase) {
    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
        return [const Color(0xFF90CAF9), const Color(0xFF1E88E5)]; // Azul
      case 'FOLICULAR':
        return [const Color(0xFF9C27B0), const Color(0xFF673AB7)]; // Morado
      case 'OVULATORIA':
        return [const Color(0xFFFF4081), const Color(0xFFE91E63)]; // Rosa
      case 'LUTEA':
        return [const Color(0xFFFFB74D), const Color(0xFFF57C00)]; // Naranja
      default:
        return [Colors.grey.shade300, Colors.grey.shade400];
    }
  }

  String _obtenerEmojiAnimo(String animo) {
    switch (animo.toUpperCase()) {
      case 'RADIANTE': return '😄 Alegre';
      case 'TRISTE': return '😢 Triste';
      case 'IRRITABLE': return '😡 Irritable';
      case 'CANSADA': return '😴 Cansada';
      default: return '😐 Neutral';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FC),
      appBar: AppBar(
        title: const Text("Historial & Ciclo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
      ),
      body: _cargandoDatos
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C)))
          : Column(
        children: [
          _buildCabeceraMes(),
          _buildCalendarioMatriz(),
          _buildLeyendaFases(),
          const Divider(height: 1),
          Expanded(child: _buildPanelVistaPreviaEjercicios()),
        ],
      ),
    );
  }

  Widget _buildCabeceraMes() {
    final mesesNombres = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"];
    return Container(
      color: const Color(0xFF4A148C),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () => setState(() => _mesActual = DateTime(_mesActual.year, _mesActual.month - 1)),
          ),
          Text(
            "${mesesNombres[_mesActual.month - 1]} ${_mesActual.year}",
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: () => setState(() => _mesActual = DateTime(_mesActual.year, _mesActual.month + 1)),
          ),
        ],
      ),
    );
  }

  // MATRIZ DEL CALENDARIO
  Widget _buildCalendarioMatriz() {
    final primerDiaMes = DateTime(_mesActual.year, _mesActual.month, 1);
    final ultimoDiaMes = DateTime(_mesActual.year, _mesActual.month + 1, 0);

    int offsetDias = primerDiaMes.weekday - 1;
    int totalCeldas = offsetDias + ultimoDiaMes.day;

    final diasSemanaLetras = ["L", "M", "X", "J", "V", "S", "D"];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: diasSemanaLetras.map((letra) => Text(letra, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))).toList(),
          ),
          const SizedBox(height: 8),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCeldas,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < offsetDias) return const SizedBox.shrink();

              int numeroDia = index - offsetDias + 1;
              DateTime fechaCelda = DateTime(_mesActual.year, _mesActual.month, numeroDia);

              List<entrenamiento_model> entrenamientosEseDia = _obtenerEntrenamientosPorDia(fechaCelda);
              bool tieneEntrenamiento = entrenamientosEseDia.isNotEmpty;
              bool esHoy = DateTime.now().year == fechaCelda.year && DateTime.now().month == fechaCelda.month && DateTime.now().day == fechaCelda.day;
              bool esSeleccionado = _diaSeleccionado.year == fechaCelda.year && _diaSeleccionado.month == fechaCelda.month && _diaSeleccionado.day == fechaCelda.day;

              String faseHormonalCelda = ciclo_simulado_helper.calcularFaseParaFecha(
                fechaObjetivo: fechaCelda,
                diaCicloHoy: _diaCicloHoy,
                duracionCiclo: _duracionCiclo,
              );
              List<Color> gradienteHormonal = _obtenerColorsFase(faseHormonalCelda);
              Color colorHormonal = gradienteHormonal.first;

              return GestureDetector(
                onTap: () => setState(() => _diaSeleccionado = fechaCelda),
                child: Container(
                  decoration: BoxDecoration(
                    color: esSeleccionado
                        ? const Color(0xFFE1BEE7)
                        : (esHoy ? Colors.red.shade50 : (tieneEntrenamiento ? const Color(0xFFF3E5F5) : Colors.transparent)),
                    borderRadius: BorderRadius.circular(12),
                    border: esHoy ? Border.all(color: Colors.red.shade400, width: 2) : null, // Borde rojo para Hoy
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "$numeroDia",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: tieneEntrenamiento || esHoy ? FontWeight.bold : FontWeight.normal,
                              color: esHoy ? Colors.red.shade900 : (tieneEntrenamiento ? const Color(0xFF4A148C) : Colors.black87),
                            ),
                          ),
                        ],
                      ),
                      if (tieneEntrenamiento)
                        const Positioned(
                          top: 4,
                          child: Icon(Icons.circle, size: 5, color: Color(0xFF9C27B0)),
                        ),
                      Positioned(
                        bottom: 4,
                        child: Container(
                          width: 16,
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: gradienteHormonal,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeyendaFases() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildItemLeyenda("Menstrual", _obtenerColorsFase("MENSTRUAL")),
          _buildItemLeyenda("Folicular", _obtenerColorsFase("FOLICULAR")),
          _buildItemLeyenda("Ovulatoria", _obtenerColorsFase("OVULATORIA")),
          _buildItemLeyenda("Lútea", _obtenerColorsFase("LUTEA")),
        ],
      ),
    );
  }

  Widget _buildItemLeyenda(String texto, List<Color> colores) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colores), // Gradiente en leyenda
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // PANEL DE VISTA PREVIA (ENTRENAMIENTOS DESPLEGABLES Y SÍNTOMAS REGISTRADOS)
  Widget _buildPanelVistaPreviaEjercicios() {
    List<entrenamiento_model> entrenamientosSeleccionados = _obtenerEntrenamientosPorDia(_diaSeleccionado);
    sintomas_model? sintomasSeleccionados = _obtenerSintomasPorDia(_diaSeleccionado);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // ================= SECCIÓN 1: SÍNTOMAS Y BIENESTAR (TÍTULO Y BOTÓN FUERA) =================
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
                "SÍNTOMAS Y BIENESTAR",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54)
            ),
            TextButton.icon(
              icon: const Icon(Icons.add_reaction_outlined, size: 16, color: Color(0xFF4A148C)),
              label: const Text("Registrar", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => modal_registro_sintomas(
                    idUsuario: widget.usuarioDatos['id'].toString(),
                    fechaSeleccionada: _diaSeleccionado,
                  ),
                ).then((_) => _cargarDatosCompletos());
              },
            )
          ],
        ),
        const SizedBox(height: 6), // Espaciado entre el título fuera y la caja blanca
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: sintomasSeleccionados == null
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text("No has reportado síntomas físicos ni de ánimo para este día.", style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Ánimo: ${_obtenerEmojiAnimo(sintomasSeleccionados.animo)}",
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)
                    ),
                    Row(
                      children: [
                        const Text("Energía: ", style: TextStyle(fontSize: 11, color: Colors.grey)),
                        Row(
                          children: List.generate(5, (i) => Icon(
                              Icons.bolt,
                              size: 20,
                              color: i < sintomasSeleccionados.nivelEnergia ? Colors.amber : Colors.grey.shade200
                          )),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                sintomasSeleccionados.sintomas.isEmpty || sintomasSeleccionados.sintomas.contains('NINGUNO')
                    ? const Text("Sin síntomas físicos", style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic))
                    : Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: sintomasSeleccionados.sintomas.map((sintoma) {
                    String nombreLimpio = sintoma.replaceAll('_', ' ').toLowerCase();
                    nombreLimpio = nombreLimpio.isEmpty ? '' : '${nombreLimpio[0].toUpperCase()}${nombreLimpio.substring(1)}';
                    return Chip(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: const Color(0xFFF3E5F5),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      label: Text(nombreLimpio, style: const TextStyle(fontSize: 12.5, color: Color(0xFF4A148C), fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // HISTORIAL DE ENTRENAMIENTO (DESPLEGABLE POR RUTINA)
        const Text("SESIONES DE ENTRENAMIENTO", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 6),

        if (entrenamientosSeleccionados.isEmpty)
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
            child: const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Text("Ningún entrenamiento realizado en esta fecha.", style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
              ),
            ),
          )
        else
        // Agrupamos dinámicamente los ejercicios por el nombre de la rutina utilizada
          Builder(builder: (context) {
            Map<String, List<entrenamiento_model>> agrupadosPorRutina = {};
            for (var e in entrenamientosSeleccionados) {
              String nombreRutina = e.nombreRutina ?? "Entrenamiento Libre";
              agrupadosPorRutina.putIfAbsent(nombreRutina, () => []).add(e);
            }

            return Column(
              children: agrupadosPorRutina.entries.map((itemRutina) {
                String nombreRutina = itemRutina.key;
                List<entrenamiento_model> seriesDeLaRutina = itemRutina.value;

                // Sub-agrupamos internamente por nombre de ejercicio para pintarlo limpio al desplegar
                Map<String, List<entrenamiento_model>> agrupadosPorEjercicio = {};
                for (var s in seriesDeLaRutina) {
                  agrupadosPorEjercicio.putIfAbsent(s.nombreEjercicio, () => []).add(s);
                }

                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      iconColor: const Color(0xFF4A148C),
                      title: Text(
                        nombreRutina.toUpperCase(),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                      ),
                      subtitle: Text(
                        "${agrupadosPorEjercicio.keys.length} Ejercicios realizados",
                        style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: agrupadosPorEjercicio.entries.map((ejercicioItem) {
                              String nombreEj = ejercicioItem.key;
                              List<entrenamiento_model> sets = ejercicioItem.value;

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(nombreEj.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                                    const SizedBox(height: 4),
                                    ...sets.map((setInfo) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Serie ${setInfo.series}", style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                          Text(
                                            "${setInfo.repeticiones} Reps  x  ${setInfo.peso} Kgs",
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                                          ),
                                        ],
                                      ),
                                    )),
                                    const Divider(color: Color(0xFFF3E5F5), thickness: 1),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          }),
      ],
    );
  }
}