import 'package:flutter/material.dart';
import '../tema/tokens.dart';
import 'agro_boton.dart';

// Ventana de confirmación con el estilo de la app (aparece con un pequeño "pop").
// Devuelve true si el usuario aceptó.
Future<bool> confirmarAgro(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String textoSi = 'Sí, continuar',
  String textoNo = 'No',
  bool destructivo = false,
  IconData? icono,
}) async {
  final r = await _mostrar<bool>(
    context,
    _CajaDialogo(
      titulo: titulo,
      mensaje: mensaje,
      icono: icono ?? (destructivo ? Icons.warning_amber_rounded : Icons.help_outline_rounded),
      destructivo: destructivo,
      botones: (c) => [
        Expanded(
          child: AgroBoton(
            texto: textoNo,
            tipo: TipoBoton.suave,
            onPressed: () => Navigator.of(c).pop(false),
          ),
        ),
        const SizedBox(width: Espacio.m),
        Expanded(
          child: AgroBoton(
            texto: textoSi,
            tipo: destructivo ? TipoBoton.destructivo : TipoBoton.principal,
            onPressed: () => Navigator.of(c).pop(true),
          ),
        ),
      ],
    ),
  );
  return r == true;
}

// Ventana con un solo botón. `destacado` muestra un texto grande, por ejemplo el código de un lote.
Future<void> avisoAgro(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String? destacado,
  String textoBoton = 'Entendido',
  IconData icono = Icons.check_circle_outline_rounded,
}) async {
  await _mostrar<void>(
    context,
    _CajaDialogo(
      titulo: titulo,
      mensaje: mensaje,
      icono: icono,
      destacado: destacado,
      botones: (c) => [
        Expanded(
          child: AgroBoton(
            texto: textoBoton,
            tipo: TipoBoton.secundario,
            onPressed: () => Navigator.of(c).pop(),
          ),
        ),
      ],
    ),
  );
}

Future<T?> _mostrar<T>(BuildContext context, Widget caja) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: Colors.black.withAlpha(140),
    transitionDuration: context.sinAnimaciones ? Duration.zero : const Duration(milliseconds: 320),
    pageBuilder: (c, a, b) => caja,
    transitionBuilder: (c, animacion, _, hijo) {
      final curva = CurvedAnimation(
        parent: animacion,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animacion,
        child: ScaleTransition(scale: Tween<double>(begin: 0.9, end: 1.0).animate(curva), child: hijo),
      );
    },
  );
}

// Caja visual de las ventanas de confirmación y de aviso.
class _CajaDialogo extends StatelessWidget {
  final String titulo;
  final String mensaje;
  final IconData icono;
  final bool destructivo;
  final String? destacado;
  final List<Widget> Function(BuildContext) botones;

  const _CajaDialogo({
    required this.titulo,
    required this.mensaje,
    required this.icono,
    required this.botones,
    this.destructivo = false,
    this.destacado,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final color = destructivo ? c.malo : c.verde;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espacio.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: c.tarjeta,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radios.extra),
              side: BorderSide(color: c.borde),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Espacio.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withAlpha(34),
                      borderRadius: BorderRadius.circular(Radios.medio),
                    ),
                    child: Icon(icono, color: color),
                  ),
                  const SizedBox(height: Espacio.m),
                  Text(titulo, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: Espacio.s),
                  Text(mensaje, style: TextStyle(fontSize: 14, height: 1.4, color: c.suave)),
                  if (destacado != null) ...[
                    const SizedBox(height: Espacio.m),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: Espacio.m),
                      decoration: BoxDecoration(
                        color: c.panel,
                        borderRadius: BorderRadius.circular(Radios.medio),
                      ),
                      child: Text(
                        destacado!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: c.verde,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Espacio.xl),
                  Row(children: botones(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
