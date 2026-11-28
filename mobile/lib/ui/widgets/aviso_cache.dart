import 'package:flutter/material.dart';
import '../../core/formato.dart';
import '../tema/tokens.dart';

// Franja que avisa que los datos mostrados vienen del teléfono y pueden estar desactualizados.
class AvisoCache extends StatelessWidget {
  final DateTime? fecha;
  const AvisoCache({super.key, this.fecha});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final cuando = fecha == null ? ' guardados' : ' del ${fmtFechaCache(fecha!)}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.s + 2),
      decoration: BoxDecoration(
        color: c.ambar.withAlpha(36),
        border: Border(bottom: BorderSide(color: c.ambar.withAlpha(90))),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: c.ambarOscuro),
          const SizedBox(width: Espacio.s),
          Expanded(
            child: Text(
              'Sin conexión · datos$cuando, pueden estar desactualizados',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.tinta),
            ),
          ),
        ],
      ),
    );
  }
}
