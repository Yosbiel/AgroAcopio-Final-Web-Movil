import 'package:flutter/material.dart';
import '../tema/tokens.dart';
import 'presionable.dart';

// Tipos de botón. Cada uno tiene un significado:
//   principal   = la acción más importante de la pantalla (ámbar)
//   secundario  = acción normal (verde)
//   destructivo = acción que borra o cancela algo (rojo)
//   suave       = acción de apoyo, como "Cerrar" o "No" (gris verdoso)
enum TipoBoton { principal, secundario, destructivo, suave }

// Botón de la app con su tipo (principal, secundario, destructivo o suave) y estado de carga.
class AgroBoton extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final TipoBoton tipo;
  final IconData? icono;
  final bool cargando;
  final bool expandido;

  // Brillo que cruza el botón de vez en cuando (solo para el botón principal de la pantalla).
  final bool brillo;

  const AgroBoton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.tipo = TipoBoton.principal,
    this.icono,
    this.cargando = false,
    this.expandido = true,
    this.brillo = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    Color fondo;
    Color frente;
    switch (tipo) {
      case TipoBoton.principal:
        fondo = c.ambarOscuro;
        frente = Colors.white;
      case TipoBoton.secundario:
        fondo = c.verde;
        frente = c.sobreVerde;
      case TipoBoton.destructivo:
        fondo = c.malo;
        frente = Colors.white;
      case TipoBoton.suave:
        fondo = c.panel;
        frente = c.tinta;
    }

    final activo = onPressed != null && !cargando;

    Widget boton = FilledButton(
      onPressed: activo ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: fondo,
        foregroundColor: frente,
        disabledBackgroundColor: fondo.withAlpha(90),
        disabledForegroundColor: frente.withAlpha(170),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (cargando)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: frente),
            )
          else if (icono != null)
            Icon(icono, size: 20),
          if (cargando || icono != null) const SizedBox(width: 8),
          Flexible(child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );

    if (activo) boton = Presionable(child: boton);

    if (brillo && activo && !context.sinAnimaciones) {
      boton = ClipRRect(
        borderRadius: BorderRadius.circular(Radios.medio),
        child: Stack(
          children: [
            boton,
            const Positioned.fill(child: IgnorePointer(child: _Destello())),
          ],
        ),
      );
    }

    return expandido ? SizedBox(width: double.infinity, child: boton) : boton;
  }
}

// Franja de luz que cruza el botón durante un instante cada 7 segundos.
class _Destello extends StatefulWidget {
  const _Destello();

  @override
  State<_Destello> createState() => _DestelloState();
}

// Mueve la franja de luz del destello durante el primer tramo de cada ciclo.
class _DestelloState extends State<_Destello> with SingleTickerProviderStateMixin {
  late final AnimationController _control =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final ancho = caja.maxWidth;
        return AnimatedBuilder(
          animation: _control,
          builder: (context, _) {
            // Solo se mueve durante el primer 16 % del ciclo; el resto del tiempo está quieto.
            final avance = (_control.value / 0.16).clamp(0.0, 1.0).toDouble();
            final x = -0.6 * ancho + avance * 1.9 * ancho;
            return Opacity(
              opacity: avance > 0 && avance < 1 ? 1 : 0,
              child: Transform.translate(
                offset: Offset(x, 0),
                child: Transform(
                  transform: Matrix4.skewX(-0.3),
                  child: SizedBox(
                    width: ancho * 0.45,
                    height: double.infinity,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0x00FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
