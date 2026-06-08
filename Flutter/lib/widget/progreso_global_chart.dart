import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/informe_global_model.dart';

class progreso_global_chart extends StatelessWidget {
  final List<informe_global_model> datos;

  const progreso_global_chart({Key? key, required this.datos}) : super(key: key);

  Color _obtenerColorFase(String fase) {
    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
      case 'MENSTRUACION':
        return const Color(0xFF1E88E5); // Azul
      case 'FOLICULAR':
        return const Color(0xFF9C27B0); // Morado
      case 'OVULATORIA':
        return const Color(0xFFFF4081); // Rosa
      case 'LUTEA':
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (datos.isEmpty) {
      return const Center(child: Text("Sin datos de rendimiento analizados.", style: TextStyle(color: Colors.grey)));
    }

    // Convertir a puntos (X: Índice de la fase, Y: Porcentaje de rendimiento)
    List<FlSpot> spots = [];
    for (int i = 0; i < datos.length; i++) {
      spots.add(FlSpot(i.toDouble(), datos[i].rendimientoRelativoPercentage));
    }

    return Padding(
      padding: const EdgeInsets.only(right: 20, left: 10, top: 10, bottom: 5),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            // EJE Y: Muestra % (ej: +10%, -5%)
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  return Text(
                    "${value >= 0 ? '+' : ''}${value.toInt()}%",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 10, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            // EJE X: Muestra el nombre de las fases devueltas por tu Java
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 25,
                getTitlesWidget: (value, meta) {
                  int idx = value.toInt();
                  if (idx >= 0 && idx < datos.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        datos[idx].fase,
                        style: const TextStyle(color: Colors.black87, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (datos.length - 1).toDouble(),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: const Color(0xFF4A148C),
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: _obtenerColorFase(datos[index].fase),
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(show: false),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: const Color(0xFF303030),
              getTooltipItems: (List<LineBarSpot> touchedSpots) {
                return touchedSpots.map((barSpot) {
                  final index = barSpot.spotIndex;
                  final item = datos[index];
                  return LineTooltipItem(
                    "${item.fase}\n",
                    TextStyle(color: _obtenerColorFase(item.fase), fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: "Fuerza: ${item.rendimientoRelativoPercentage >= 0 ? '+' : ''}${item.rendimientoRelativoPercentage}%\n",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }
}