import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/progreso_ejercicio_especifico_model.dart';
import '../widget/progreso_ejercicio_chart.dart';

class ProgresoEjercicioScreen extends StatefulWidget {
  final String idEjercicio;
  final String nombreEjercicio;
  final String idUsuario;

  const ProgresoEjercicioScreen({
    Key? key,
    required this.idEjercicio,
    required this.nombreEjercicio,
    required this.idUsuario, // 👈 Requerido
  }) : super(key: key);

  @override
  _ProgresoEjercicioScreenState createState() => _ProgresoEjercicioScreenState();
}

class _ProgresoEjercicioScreenState extends State<ProgresoEjercicioScreen> {
  List<progreso_ejercicio_especifico_model> historialPuntos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  void _cargarHistorial() async {
    // 🌐 La URL ahora se genera de forma 100% dinámica usando widget.idUsuario y widget.idEjercicio
    final String urlFinal = "http://10.0.2.2:8080/api/informes/ejercicio/${widget.idEjercicio}/usuario/${widget.idUsuario}";
    print("🔍 Consultando progreso dinámico en: $urlFinal");

    try {
      final response = await http.get(Uri.parse(urlFinal));
      if (response.statusCode == 200) {
        final List<dynamic> jsonDescodificado = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          historialPuntos = jsonDescodificado.map((item) => progreso_ejercicio_especifico_model.fromJson(item)).toList();
          cargando = false;
        });
      } else {
        print("⚠️ Error del servidor: Código ${response.statusCode}");
        setState(() { historialPuntos = []; cargando = false; });
      }
    } catch (e) {
      print("❌ Fallo de red al cargar historial: $e");
      setState(() { historialPuntos = []; cargando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FC),
      appBar: AppBar(
        title: Text(
          widget.nombreEjercicio.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A148C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C)))
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                "Evolución del Rendimiento en ${widget.nombreEjercicio}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))
            ),
            const SizedBox(height: 4),
            Text(
              "Progresión de cargas con las fases del ciclo",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            Container(
              height: 250,
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: progreso_ejercicio_chart(datos: historialPuntos),
            ),
            const SizedBox(height: 20),
            _buildLeyendaFases(),
          ],
        ),
      ),
    );
  }

  Widget _buildLeyendaFases() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                "Fase hormonal correspondiente:",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _itemLeyenda("Menstrual", const Color(0xFF1E88E5)),
                _itemLeyenda("Folicular", const Color(0xFF673AB7)),
                _itemLeyenda("Ovulatoria", const Color(0xFFE91E63)),
                _itemLeyenda("Lútea", const Color(0xFFF57C00)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemLeyenda(String nombre, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(nombre, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }
}