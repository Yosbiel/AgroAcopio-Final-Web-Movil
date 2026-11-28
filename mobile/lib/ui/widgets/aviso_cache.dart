import 'package:flutter/material.dart';
import '../../core/formato.dart';

// Franja que avisa que los datos mostrados vienen del teléfono y pueden estar viejos.
class AvisoCache extends StatelessWidget {
  final DateTime? fecha;
  const AvisoCache({super.key, this.fecha});

  @override
  Widget build(BuildContext context) {
    final cuando = fecha == null ? ' guardados' : ' del ${fmtFechaCache(fecha!)}';
    return Container(
      width: double.infinity,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sin conexión · datos$cuando, pueden estar desactualizados',
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
