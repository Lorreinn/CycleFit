import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/progreso_ejercicio_especifico_model.dart';

class progreso_ejercicio_chart extends StatelessWidget {
  final List<progreso_ejercicio_especifico_model> datos;

  const progreso_ejercicio_chart({Key? key, required this.datos}) : super(key: key);

  Color _obtenerColorPorFase(String fase) {
    if (fase.contains('MENSTRUAL') || fase.contains('MENSTRUACION')) return const Color(0xFF1E88E5);
    if (fase.contains('FOLICULAR')) return const Color(0xFF673AB7);
    if (fase.contains('OVULATORIA')) return const Color(0xFFE91E63);
    if (fase.contains('LUTEA')) return const Color(0xFFF57C00);
    return const Color(0xFF4A148C);
  }

  @override
  Widget build(BuildContext context) {
    if (datos.isEmpty) {
      return const Center(
        child: Text(
          "Sin histórico de entrenamiento.",
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      );
    }

    // 1. AGRUPACIÓN ESTADÍSTICA: Nos quedamos con el mejor 1RM de cada día.
    Map<String, progreso_ejercicio_especifico_model> agrupadosPorDia = {};

    for (var registro in datos) {
      // Creamos una clave única para cada día (ej: "2026-05-26")
      String claveDia = "${registro.fecha.year}-${registro.fecha.month.toString().padLeft(2, '0')}-${registro.fecha.day.toString().padLeft(2, '0')}";

      if (!agrupadosPorDia.containsKey(claveDia)) {
        agrupadosPorDia[claveDia] = registro;
      } else {
        // Si ya hay un registro de este día, conservamos el que tenga mayor 1RM
        if (registro.unRMEstimado > agrupadosPorDia[claveDia]!.unRMEstimado) {
          agrupadosPorDia[claveDia] = registro;
        }
      }
    }

    // 2. Convertimos el mapa de nuevo a una lista y la ordenamos cronológicamente
    List<progreso_ejercicio_especifico_model> datosUnicosPorDia = agrupadosPorDia.values.toList();
    datosUnicosPorDia.sort((a, b) => a.fecha.compareTo(b.fecha));

    DateTime fechaBase = datosUnicosPorDia.first.fecha;
    List<FlSpot> spots = [];

    // 3. Como ahora solo hay un punto por día estricto, volvemos a usar la diferencia en días
    for (var registro in datosUnicosPorDia) {
      double x = registro.fecha.difference(fechaBase).inDays.toDouble();
      double y = registro.unRMEstimado;
      spots.add(FlSpot(x, y));
    }

    // 4. Gradiente dinámico por tramos
    List<Color> coloresLinea = [];
    List<double> stopsGradiente = [];

    if (spots.length == 1) {
      Color colorUnico = _obtenerColorPorFase(datosUnicosPorDia.first.faseCiclo);
      coloresLinea = [colorUnico, colorUnico];
      stopsGradiente = [0.0, 1.0];
    } else {
      double minX = spots.first.x;
      double maxX = spots.last.x;
      double rangoX = maxX - minX == 0 ? 1.0 : maxX - minX;

      for (int i = 0; i < spots.length; i++) {
        Color colorFase = _obtenerColorPorFase(datosUnicosPorDia[i].faseCiclo);
        coloresLinea.add(colorFase);
        double posicionRelativa = (spots[i].x - minX) / rangoX;
        stopsGradiente.add(posicionRelativa.clamp(0.0, 1.0));
      }
    }

    // 5. Zoom Inteligente del eje Y
    double maximo1RM = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    double minimo1RM = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);

    double yMinimoCalculado = (minimo1RM - 10).clamp(0, double.infinity);
    double yMaximoCalculado = minimo1RM == maximo1RM ? (maximo1RM + 10) : maximo1RM + 15;

    double diferenciaY = yMaximoCalculado - yMinimoCalculado;
    double intervaloY = (diferenciaY / 3) <= 0 ? 10.0 : (diferenciaY / 3).ceilToDouble();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withOpacity(0.06),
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
              reservedSize: 40,
              interval: intervaloY,
              getTitlesWidget: (value, meta) => Text(
                "${value.toInt()}kg",
                style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: (spots.last.x - spots.first.x) / 3 > 0 ? ((spots.last.x - spots.first.x) / 3).ceilToDouble() : 1,
              getTitlesWidget: (value, meta) {
                DateTime fechaCorrespondiente = fechaBase.add(Duration(days: value.toInt()));
                return Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    "${fechaCorrespondiente.day}/${fechaCorrespondiente.month.toString().padLeft(2, '0')}",
                    style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w500),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: spots.first.x,
        maxX: spots.last.x,
        minY: yMinimoCalculado,
        maxY: yMaximoCalculado,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.2, // Línea ligeramente curva y elegante
            gradient: LinearGradient(
              colors: coloresLinea,
              stops: stopsGradiente,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: _obtenerColorPorFase(datosUnicosPorDia[index].faseCiclo),
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF4A148C).withOpacity(0.08),
                  const Color(0xFF4A148C).withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}