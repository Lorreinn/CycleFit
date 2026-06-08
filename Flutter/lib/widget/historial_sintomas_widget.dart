import 'package:flutter/material.dart';
import '../models/sintomas_model.dart';
import '../services/sintomas_service.dart';

class historial_sintomas_widget extends StatelessWidget {
  final String idUsuario;
  final SintomasService _sintomasService = SintomasService();

  historial_sintomas_widget({Key? key, required this.idUsuario}) : super(key: key);

  // Traductor de emojis para la interfaz
  String _obtenerEmoji(String animo) {
    switch (animo.toUpperCase()) {
      case 'RADIANTE': return '😄';
      case 'TRISTE': return '😢';
      case 'IRRITABLE': return '😡';
      case 'CANSADA': return '😴';
      default: return '😐';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<sintomas_model>>(
      // Cada vez que se cargue la pantalla, consulta los registros guardados
      future: _sintomasService.obtenerHistorial(idUsuario),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C)));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              "Aún no has registrado tus síntomas de ningún día.",
              style: TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          );
        }

        final historial = snapshot.data!;

        return ListView.builder(
          shrinkWrap: true, // Permite meterlo dentro de un SingleChildScrollView
          physics: const NeverScrollableScrollPhysics(),
          itemCount: historial.length,
          itemBuilder: (context, index) {
            final registro = historial[index];
            final String fechaFormateada = "${registro.fecha.day}/${registro.fecha.month.toString().padLeft(2, '0')}";

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade100)
              ),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fecha fija a la izquierda
                    Column(
                      children: [
                        Text(fechaFormateada, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF4A148C))),
                        const SizedBox(height: 4),
                        Text(_obtenerEmoji(registro.animo), style: const TextStyle(fontSize: 24)),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Detalles a la derecha
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Barra de energía simulada
                          Row(
                            children: [
                              const Text("Energía: ", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                              Row(
                                children: List.generate(5, (i) => Icon(
                                    Icons.bolt,
                                    size: 14,
                                    color: i < registro.nivelEnergia ? Colors.amber : Colors.grey.shade300
                                )),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Chips de síntomas guardados ese día
                          registro.sintomas.isEmpty || registro.sintomas.contains('NINGUNO')
                              ? const Text("Sin síntomas físicos", style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic))
                              : Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            children: registro.sintomas.map((sintoma) {
                              // Embellecemos el texto (ej: "DOLOR_DE_ESPALDA" -> "Dolor de espalda")
                              String nombreLimpio = sintoma.replaceAll('_', ' ').toLowerCase();
                              nombreLimpio = nombreLimpio.isEmpty ? '' : '${nombreLimpio[0].toUpperCase()}${nombreLimpio.substring(1)}';

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3E5F5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                    nombreLimpio,
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF4A148C), fontWeight: FontWeight.w500)
                                ),
                              );
                            }).toList(),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}