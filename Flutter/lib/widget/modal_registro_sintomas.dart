import 'package:flutter/material.dart';
import '../models/sintomas_model.dart';
import '../services/sintomas_service.dart';

class modal_registro_sintomas extends StatefulWidget {
  final String idUsuario;
  final DateTime fechaSeleccionada; // 🌟 1. Añadimos la variable de la fecha

  const modal_registro_sintomas({
    Key? key,
    required this.idUsuario,
    required this.fechaSeleccionada, // 🌟 2. La pedimos obligatoria en el constructor
  }) : super(key: key);

  @override
  State<modal_registro_sintomas> createState() => _ModalRegistroSintomasState();
}

class _ModalRegistroSintomasState extends State<modal_registro_sintomas> {
  final SintomasService _sintomasService = SintomasService();

  // Estados locales del formulario
  String _animoSeleccionado = 'NEUTRAL';
  double _nivelEnergia = 3.0; // Valor medio inicial (1 al 5)

  final List<String> _sintomasDisponibles = [
    'Cólicos', 'Dolor de Cabeza', 'Fatiga', 'Hinchazón', 'Sensibilidad en los pechos', 'Insomnio', 'Acné',
    'Cambios de humor', 'Dolor de espalda', 'Ninguno'
  ];
  final List<String> _sintomasSeleccionados = [];

  final Map<String, String> _emojisAnimo = {
    'RADIANTE': '😄',
    'NEUTRAL': '😐',
    'TRISTE': '😢',
    'IRRITABLE': '😡',
    'CANSADA': '😴',
  };

  void _guardar() async {
    final nuevoRegistro = sintomas_model(
      idUsuario: widget.idUsuario,
      fecha: widget.fechaSeleccionada,
      animo: _animoSeleccionado,
      nivelEnergia: _nivelEnergia.toInt(),
      sintomas: _sintomasSeleccionados.map((s) => s.toUpperCase().replaceAll(' ', '_')).toList(),
    );

    bool exito = await _sintomasService.guardarSintomasDelDia(nuevoRegistro);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exito ? "¡Registro guardado correctamente!" : "Error al sincronizar datos"),
          backgroundColor: exito ? Colors.green.shade700 : Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
          top: 20, left: 20, right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            const Text("¿Cómo te sientes hoy?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
            const Divider(height: 24),

            // 1. CONTROL DE ÁNIMO (EMOJIS)
            const Text("Estado de ánimo", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _emojisAnimo.entries.map((entry) {
                bool seleccionado = _animoSeleccionado == entry.key;
                return GestureDetector(
                  onTap: () => setState(() => _animoSeleccionado = entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: seleccionado ? const Color(0xFFF3E5F5) : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: seleccionado ? const Color(0xFF9C27B0) : Colors.transparent, width: 2),
                    ),
                    child: Text(entry.value, style: const TextStyle(fontSize: 28)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // 2. NIVEL DE ENERGÍA (SLIDER)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Nivel de Energía", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
                Text("${_nivelEnergia.toInt()} / 5", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
              ],
            ),
            Slider(
              value: _nivelEnergia,
              min: 1.0,
              max: 5.0,
              divisions: 4,
              activeColor: const Color(0xFF9C27B0),
              inactiveColor: const Color(0xFFE1BEE7),
              onChanged: (val) => setState(() => _nivelEnergia = val),
            ),

            // 3. SÍNTOMAS (CHIPS MULTISELECCIÓN)
            const Text("Síntomas Físicos", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _sintomasDisponibles.map((sintoma) {
                bool seleccionado = _sintomasSeleccionados.contains(sintoma);
                return FilterChip(
                  label: Text(sintoma, style: TextStyle(fontSize: 12, color: seleccionado ? Colors.white : Colors.black87)),
                  selected: seleccionado,
                  selectedColor: const Color(0xFF4A148C),
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (bool valor) {
                    setState(() {
                      if (valor) {
                        if (sintoma == 'Ninguno') {
                          _sintomasSeleccionados.clear();
                        } else {
                          _sintomasSeleccionados.remove('Ninguno');
                        }
                        _sintomasSeleccionados.add(sintoma);
                      } else {
                        _sintomasSeleccionados.remove(sintoma);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // BOTÓN GUARDAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A148C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _guardar,
                child: const Text("Registrar Hoy", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}