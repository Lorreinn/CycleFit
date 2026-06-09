import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';
import '../services/recuperacion_service.dart';

/// Pantalla que procesa y muestra el estado de recuperación anatómica de la usuaria.
///
/// Utiliza un mapa de calor corporal (`BodyHeatmap`) para pintar los grupos musculares
/// según la fase hormonal en la que fueron entrenados y lista las horas de recuperación restantes.
class recuperacion_screen extends StatefulWidget {
  final List<recuperacion_service> musculosEnRecuperacion;

  /// Crea una instancia de [recuperacion_screen].
  const recuperacion_screen({Key? key, required this.musculosEnRecuperacion}) : super(key: key);

  @override
  State<recuperacion_screen> createState() => _recuperacion_screenState();
}

class _recuperacion_screenState extends State<recuperacion_screen> {

  /// Normaliza los textos identificadores enviados por el Backend y los asocia
  /// con constantes fuertemente tipadas de la librería `flutter_body_heatmap`.
  ///
  /// Retorna un enum [Muscle] o `null` si la cadena no encuentra una equivalencia nativa.
  Muscle? _traducirMusculoAPI(String nombreAPI) {
    switch (nombreAPI.toLowerCase().trim()) {
      case 'pectorals': case 'pecho': case 'chest': return Muscle.chest;
      case 'biceps': case 'bíceps': return Muscle.biceps;
      case 'triceps': case 'tríceps': return Muscle.triceps;
      case 'quads': case 'cuádriceps': return Muscle.quadriceps;
      case 'glutes': case 'glúteos': case 'gluteos': return Muscle.gluteal;
      case 'hamstrings': case 'femorales': case 'isquiotibiales': return Muscle.hamstring;
      case 'calves': case 'gemelos': case 'pantorrillas': return Muscle.calves;
      case 'abs': case 'abdominales': return Muscle.abs;
      default: return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // PARA DEPURAR:
    print("Músculos recibidos en la pantalla de recuperación: ${widget.musculosEnRecuperacion.length}");
    for (var m in widget.musculosEnRecuperacion) {
      print("-> Músculo: ${m.nombre}, Horas Restantes: ${m.horasRestantes}, Es Frontal: ${m.esFrontal}");
    }
    // Filtramos la lista para mostrar en la interfaz solo los que aún no se han recuperado (> 0 horas)
    final musculosActivos = widget.musculosEnRecuperacion.where((m) => m.horasRestantes > 0).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FC),
      appBar: AppBar(
        title: const Text(
          "Recuperación Muscular",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
      ),
      body: Column(
        children: [
          // =========MAPA DEL CUERPO HUMANO VECTORIAL==============
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCuerpoNativo(musculosActivos, esFrontal: true),
                _buildCuerpoNativo(musculosActivos, esFrontal: false),
              ],
            ),
          ),

          const Divider(height: 1, color: Colors.black12),

          // ==========BANNER INFORMATIVO CIENTÍFICO=========
          _buildBannerInformativoCientifico(),

          // ============LISTADO DINÁMICO DE MÚSCULOS==========
          Expanded(
            child: musculosActivos.isEmpty
                ? const Center(
              child: Text(
                "Todos tus músculos están al 100% descansados.",
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: musculosActivos.length,
              itemBuilder: (context, index) {
                final musculo = musculosActivos[index];
                // Llamada correcta y estática al servicio para el color
                final colorFase = RecuperacionService.obtenerColorPorFaseHormonal(musculo.faseAsociada);

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade100),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorFase.withOpacity(0.12),
                      child: Icon(Icons.fitness_center, color: colorFase, size: 18),
                    ),
                    title: Text(
                      musculo.nombre.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    subtitle: Text(
                      "Entrenado en fase: ${musculo.faseAsociada.toUpperCase()}",
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorFase,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${musculo.horasRestantes.toStringAsFixed(0)} h",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  /// Construye un bloque anatómico en base a la perspectiva especificada.
  ///
  /// Filtra los [musculos] correspondientes a la vista ([esFrontal]) y genera
  /// un diccionario estructurado mapeando cada [Muscle] con su respectivo color metabólico.
  Widget _buildCuerpoNativo(List<recuperacion_service> musculos, {required bool esFrontal}) {
    Map<Muscle, MuscleData> mapaDeColores = {};

    for (var musculo in musculos) {
      if (musculo.esFrontal == esFrontal) {
        Muscle? enumMusculo = _traducirMusculoAPI(musculo.nombre);
        if (enumMusculo != null) {
          mapaDeColores[enumMusculo] = MuscleData(
            color: RecuperacionService.obtenerColorPorFaseHormonal(musculo.faseAsociada),
          );
        }
      }
    }

    return Column(
      children: [
        Text(
          esFrontal ? "VISTA FRONTAL" : "VISTA POSTERIOR",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 11),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 240,
          width: 120,
          child: BodyHeatmap(
            side: esFrontal ? BodySide.front : BodySide.back,
            gender: BodyGender.female,
            data: mapaDeColores,
            bodyColor: Colors.grey.shade100,
            borderColor: Colors.grey.shade300,
            showBorder: true,
          ),
        ),
      ],
    );
  }

  /// Diseña el contenedor de acceso rápido a la información científica.
  Widget _buildBannerInformativoCientifico() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1BEE7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, color: Color(0xFF4A148C), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Ciencia Hormonal & Muscular",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF4A148C)),
                ),
                SizedBox(height: 2),
                Text(
                  "¿Por qué mis horas varían según mi ciclo?",
                  style: TextStyle(fontSize: 11, color: Color(0xFF7B1FA2)),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A148C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
              elevation: 0,
            ),
            onPressed: () => _mostrarExplicacionCientifica(context),
            child: const Text(
              "Saber más",
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Despliega un panel modal inferior (`BottomSheet`) detallando el sustento fisiológico de la App.
  ///
  /// Desglosa la velocidad de síntesis proteica e hipertrofia de acuerdo a los estrógenos y progesterona.
  void _mostrarExplicacionCientifica(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.all(24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.amber.shade700, size: 22),
                    const SizedBox(width: 8),
                    const Text(
                      "¿Cómo influye tu ciclo?",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  "Las fluctuaciones de estrógeno y progesterona alteran directamente la velocidad con la que tus células musculares se reparan tras el entrenamiento de fuerza.",
                  style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 10),

                _buildFaseExplicacionItem(
                  titulo: "FASE FOLICULAR (Tus músculos sanan rápido)",
                  color: const Color(0xFF9C27B0),
                  texto: "Tus niveles de estrógeno están altos. Científicamente, el estrógeno actúa como un regenerador de tejidos que de manera natural estimula las células madre musculares (células satélite) evitando su degradación. Tus fibras musculares se reparan en tiempo récord y recuperas tu fuerza al 100% muy rápido.",
                ),
                _buildFaseExplicacionItem(
                  titulo: "FASE OVULATORIA (Pico máximo de fuerza)",
                  color: const Color(0xFFFF4081),
                  texto: "Es tu ventana de máxima potencia biológica. La capacidad de recuperación sigue siendo excelente y la síntesis de proteína es muy eficiente. Tu cuerpo tolera volúmenes de entrenamiento altos sin necesidad de extender los tiempos de descanso.",
                ),
                _buildFaseExplicacionItem(
                  titulo: "FASE LÚTEA (Necesitas un +40% de descanso)",
                  color: const Color(0xFFF57C00),
                  texto: "La progesterona se vuelve la hormona dominante. Al tener un carácter catabólico, ralentiza la reparación de las micro-roturas y promueve la degradación proteica. Además, aumenta la fatiga del sistema nervioso y la laxitud de ligamentos. Por seguridad y optimización celular, tus músculos requieren más horas de descanso activo.",
                ),
                _buildFaseExplicacionItem(
                  titulo: "FASE MENSTRUAL (Recuperación con cuidado)",
                  color: const Color(0xFF1E88E5),
                  texto: "Tus hormonas caen a su punto mínimo. Debido a procesos inflamatorios naturales del cuerpo, calambres y pérdida de hierro, los tejidos blandos están más sensibles. La velocidad de curación es ligeramente menor (+20% de tiempo base) y el descanso de calidad es crucial.",
                ),

                const SizedBox(height: 20),
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A148C),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Entendido",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
  /// Helper que estandariza los ítems explicativos del modal con una viñeta coloreada.
  Widget _buildFaseExplicacionItem({required String titulo, required Color color, required String texto}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 4),
                Text(texto, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
              ],
            ),
          )
        ],
      ),
    );
  }
}