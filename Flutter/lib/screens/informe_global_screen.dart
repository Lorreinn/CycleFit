import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/informe_global_model.dart';
import '../widget/progreso_global_chart.dart';

/// Interfaz que recopila los balances de rendimiento global de la usuaria.
///
/// Muestra métricas avanzadas cruzando la fuerza física desarrollada con las fluctuaciones hormonales del ciclo.
class informe_global_screen extends StatefulWidget {
  /// Inicializa la vista del balance hormonal.
  const informe_global_screen({Key? key}) : super(key: key);

  @override
  _informe_global_screenState createState() => _informe_global_screenState();
}

class _informe_global_screenState extends State<informe_global_screen> {
  /// Lista que aloja la respuesta deserializada del servidor de informes.
  List<informe_global_model> datosGlobales = [];
  /// Control de estado de carga para la renderización de un indicador de progreso.
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarInformeGlobal();
  }

  /// Realiza la petición HTTP GET directa al backend para recuperar las estadísticas históricas
  /// globales de fuerza correlacionadas con el ciclo menstrual.
  void _cargarInformeGlobal() async {

    const String url = "http://10.0.2.2:8080/api/informes/fuerza-ciclo/usuario/9";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> datosJson = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          datosGlobales = datosJson.map((e) => informe_global_model.fromJson(e)).toList();
          cargando = false;
        });
      } else {
        setState(() => cargando = false);
      }
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Balance Hormonal"), backgroundColor: const Color(0xFF4A148C)),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(height: 220, child: progreso_global_chart(datos: datosGlobales)),
              ),
            ),
            const SizedBox(height: 20),
            ...datosGlobales.map((info) => ListTile(
              leading: const Icon(Icons.analytics, color: Color(0xFF4A148C)),
              title: Text("${info.fase} (${info.rendimientoRelativoPercentage}%)", style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(info.mensajeInsight),
            )),
          ],
        ),
      ),
    );
  }
}