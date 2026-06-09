import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../services/recuperacion_service.dart';
import 'recuperacion_screen.dart';

/// Pantalla analítica para la visualización gráfica de rendimientos y registros históricos.
///
/// Integra diagramas dinámicos de líneas y curvas suministrados por [fl_chart].
class estadistica_screen extends StatefulWidget {
  /// Llave primaria/id del atleta en la base de datos.
  final String usuarioId;
  /// Listado de colores asignados para la renderización visual según la fase hormonal.
  final List<Color> coloresFase;

  /// Constructor detallado de inicialización estadística.
  const estadistica_screen({
    Key? key,
    required this.usuarioId,
    required this.coloresFase,
  }) : super(key: key);

  @override
  State<estadistica_screen> createState() => _estadistica_screenState();
}

class _estadistica_screenState extends State<estadistica_screen> {
  late int _mesSeleccionado;
  late Future<List<dynamic>> _graficaDataFuture;

  final List<String> _nombreMeses = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];

  @override
  void initState() {
    super.initState();
    _mesSeleccionado = DateTime.now().month;
    _cargarGrafica();
  }

  /// Invoca el servicio API de autenticación o analíticas para traer la matriz de datos del mes correspondiente.
  void _cargarGrafica() {
    _graficaDataFuture = AuthService().obtenerDatosGrafica(widget.usuarioId, _mesSeleccionado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF),
      appBar: AppBar(
        title: const Text(
          "Estadísticas",
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF4A148C)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector de Meses + Título
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Rendimiento Mensual",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple.withOpacity(0.15)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _mesSeleccionado,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF4A148C)),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C), fontSize: 14),
                      onChanged: (int? nuevoMes) {
                        if (nuevoMes != null) {
                          setState(() {
                            _mesSeleccionado = nuevoMes;
                            _cargarGrafica();
                          });
                        }
                      },
                      items: List.generate(12, (index) {
                        return DropdownMenuItem<int>(
                          value: index + 1,
                          child: Text(_nombreMeses[index]),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Gráfica con FutureBuilder
            FutureBuilder<List<dynamic>>(
              future: _graficaDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 220,
                    child: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
                  );
                }
                if (snapshot.hasError) {
                  return Container(
                    height: 220,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      "Error de conexión con el servidor:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  );
                }
                return _buildGraficaRendimiento(snapshot.data, widget.coloresFase[1]);
              },
            ),
            const SizedBox(height: 32),

            // Sección Recuperación Muscular
            const Text(
              "Estado Muscular Celular",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
            ),
            const SizedBox(height: 14),
            _buildCardRecuperacionMuscular(widget.coloresFase[1]),
          ],
        ),
      ),
    );
  }

  Widget _buildCardRecuperacionMuscular(Color colorPrincipal) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorPrincipal.withOpacity(0.15), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: colorPrincipal.withOpacity(0.1),
        onTap: () async {
          // 1. Mostrar un indicador de carga (Loader) de red
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            ),
          );

          try {
            // 2. Realizar la petición real al endpoint de fatiga (retorna List<EstadoMusculo>)
            List<recuperacion_service> musculos = await AuthService().obtenerEstadoMuscular(widget.usuarioId);

            // 3. Quitamos el loader de la pantalla antes de navegar
            if (mounted) Navigator.pop(context);

            // 4. Navegar a la pantalla del Heatmap pasándole el listado real tipado
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => recuperacion_screen(musculosEnRecuperacion: musculos),
                ),
              );
            }
          } catch (e) {
            // Si ocurre un error, nos aseguramos de quitar el loader para no bloquear la app
            if (mounted) Navigator.pop(context);

            print("Error cargando fatiga desde Estadísticas: $e");
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Error al sincronizar con el servidor: $e"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorPrincipal.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.accessibility_new_rounded, color: colorPrincipal, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Ver Recuperación Muscular",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF4A148C)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Monitorea el descanso biológico de tus músculos.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: colorPrincipal.withOpacity(0.7)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGraficaRendimiento(List<dynamic>? datosRaw, Color colorPrincipal) {
    List<FlSpot> spots = [];

    if (datosRaw != null && datosRaw.isNotEmpty) {
      for (var item in datosRaw) {
        double x = double.tryParse((item['diaMes'] ?? 0).toString()) ?? 0.0;
        double y = double.tryParse((item['porcentajeFuerza'] ?? 50.0).toString()) ?? 50.0;

        if (x > 0) {
          spots.add(FlSpot(x, y));
        }
      }
      spots.sort((a, b) => a.x.compareTo(b.x));
    }

    if (spots.isEmpty) {
      return Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorPrincipal.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_outlined, color: colorPrincipal.withOpacity(0.3), size: 40),
            const SizedBox(height: 8),
            Text(
              "Sin entrenamientos en ${_nombreMeses[_mesSeleccionado - 1]}",
              style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    Color obtenerColorPorDatoRaw(double diaMes) {
      if (datosRaw == null) return colorPrincipal;

      final registro = datosRaw.firstWhere(
            (item) => (double.tryParse((item['diaMes'] ?? 0).toString()) ?? 0.0) == diaMes,
        orElse: () => null,
      );

      if (registro != null && registro['fase'] != null) {
        String faseDato = registro['fase'].toString().toUpperCase();
        if (faseDato.contains('MENSTRUAL') || faseDato.contains('MENSTRUACION')) return const Color(0xFF1E88E5);
        if (faseDato.contains('FOLICULAR')) return const Color(0xFF673AB7);
        if (faseDato.contains('OVULATORIA')) return const Color(0xFFE91E63);
        if (faseDato.contains('LUTEA')) return const Color(0xFFF57C00);
      }
      return colorPrincipal;
    }

    List<Color> coloresLineaDinamica = [];
    List<double> stopsDinamicos = [];

    if (spots.length == 1) {
      Color colorUnico = obtenerColorPorDatoRaw(spots.first.x);
      coloresLineaDinamica = [colorUnico, colorUnico];
      stopsDinamicos = [0.0, 1.0];
    } else {
      double minX = spots.first.x;
      double maxX = spots.last.x;
      double rango = maxX - minX == 0 ? 1.0 : maxX - minX;

      for (var spot in spots) {
        Color colorPunto = obtenerColorPorDatoRaw(spot.x);
        coloresLineaDinamica.add(colorPunto);

        double posicionRelativa = (spot.x - minX) / rango;
        stopsDinamicos.add(posicionRelativa.clamp(0.0, 1.0));
      }
    }

    return Container(
      height: 220,
      padding: const EdgeInsets.only(right: 24, left: 10, top: 20, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorPrincipal.withOpacity(0.05)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                getTitlesWidget: (value, meta) => Text(
                  "${value.toInt()}%",
                  style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                ),
                reservedSize: 35,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 7,
                getTitlesWidget: (value, meta) => Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Text(
                    "D¹ ${value.toInt()}",
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ),
                reservedSize: 22,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 1,
          maxX: 31,
          minY: 40,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              gradient: LinearGradient(
                colors: coloresLineaDinamica,
                stops: stopsDinamicos,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: obtenerColorPorDatoRaw(spot.x),
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    colorPrincipal.withOpacity(0.15),
                    colorPrincipal.withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}