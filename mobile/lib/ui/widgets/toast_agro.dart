import 'package:flutter/material.dart';
import '../tema/tokens.dart';

enum TipoToast { exito, error, aviso, info }

// Aviso breve que aparece abajo y se va solo (reemplaza al SnackBar por defecto).
void mostrarToastAgro(
  BuildContext context,
  String mensaje, {
  TipoToast tipo = TipoToast.info,
  Duration duracion = const Duration(milliseconds: 3800),
}) {
  final c = context.agro;
  final color = switch (tipo) {
    TipoToast.exito => c.verde,
    TipoToast.error => c.malo,
    TipoToast.aviso => c.ambar,
    TipoToast.info => c.suave,
  };
  final icono = switch (tipo) {
    TipoToast.exito => Icons.check_circle_rounded,
    TipoToast.error => Icons.error_rounded,
    TipoToast.aviso => Icons.warning_rounded,
    TipoToast.info => Icons.info_rounded,
  };

  final mensajero = ScaffoldMessenger.of(context);
  mensajero.hideCurrentSnackBar();
  mensajero.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: duracion,
      elevation: 0,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(Espacio.l, 0, Espacio.l, Espacio.l),
      padding: EdgeInsets.zero,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.m),
        decoration: BoxDecoration(
          color: c.tarjeta,
          borderRadius: BorderRadius.circular(Radios.medio),
          border: Border(left: BorderSide(color: color, width: 5)),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Icon(icono, color: color, size: 22),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Text(
                mensaje,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.tinta),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
