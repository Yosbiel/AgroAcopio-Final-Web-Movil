import 'package:flutter/material.dart';

enum TipoToast { exito, error, aviso, info }

// Notificación flotante con el estilo de los avisos de la web AgroAcopio.
void mostrarToastAgro(BuildContext context, String mensaje, {TipoToast tipo = TipoToast.info, Duration duracion = const Duration(milliseconds: 3800)}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  final oscuro = Theme.of(context).brightness == Brightness.dark;
  final color = switch (tipo) {
    TipoToast.exito => const Color(0xFF15803D),
    TipoToast.error => const Color(0xFFDC2626),
    TipoToast.aviso => const Color(0xFFF0900F),
    TipoToast.info => const Color(0xFF2563EB),
  };
  final icono = switch (tipo) {
    TipoToast.exito => Icons.check_circle_rounded,
    TipoToast.error => Icons.error_rounded,
    TipoToast.aviso => Icons.warning_rounded,
    TipoToast.info => Icons.info_rounded,
  };
  messenger.showSnackBar(SnackBar(
    duration: duracion,
    backgroundColor: oscuro ? const Color(0xFF132519) : Colors.white,
    elevation: 14,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color.withOpacity(.22))),
    content: Row(children: [
      Container(width: 5, height: 54, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)))),
      const SizedBox(width: 12), Icon(icono, color: color), const SizedBox(width: 10),
      Expanded(child: Text(mensaje, style: TextStyle(color: oscuro ? const Color(0xFFE8F5EC) : const Color(0xFF12281A), fontWeight: FontWeight.w600))),
      const SizedBox(width: 12),
    ]),
  ));
}
