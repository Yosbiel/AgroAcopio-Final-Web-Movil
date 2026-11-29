import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Cuadro rojo con un mensaje de error general (los errores de cada campo van bajo su campo).
class AvisoError extends StatelessWidget {
  final String mensaje;
  const AvisoError(this.mensaje, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Espacio.m),
      decoration: BoxDecoration(
        color: c.malo.withAlpha(28),
        borderRadius: BorderRadius.circular(Radios.medio),
        border: Border.all(color: c.malo.withAlpha(110)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: c.malo),
          const SizedBox(width: Espacio.s),
          Expanded(
            child: Text(mensaje, style: TextStyle(fontSize: 13.5, color: c.tinta)),
          ),
        ],
      ),
    );
  }
}
