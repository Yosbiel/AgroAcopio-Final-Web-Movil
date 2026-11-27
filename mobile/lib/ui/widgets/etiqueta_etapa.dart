import 'package:flutter/material.dart';
import '../../core/estados.dart';

// Pastilla de color con el nombre de la etapa del lote.
class EtiquetaEtapa extends StatelessWidget {
  final String etapa;
  const EtiquetaEtapa({super.key, required this.etapa});

  @override
  Widget build(BuildContext context) {
    final color = colorEtapa[etapa] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        etiquetaEtapa[etapa] ?? etapa,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
