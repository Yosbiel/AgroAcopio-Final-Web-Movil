import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Hace que su contenido se "hunda" un poco mientras se mantiene presionado.
// No interfiere con los toques: el botón o la tarjeta de adentro funcionan igual.
class Presionable extends StatefulWidget {
  final Widget child;
  final double escala;
  const Presionable({super.key, required this.child, this.escala = 0.96});

  @override
  State<Presionable> createState() => _PresionableState();
}

// Guarda si el dedo está apoyado para hundir el contenido.
class _PresionableState extends State<Presionable> {
  bool _abajo = false;

  void _cambiar(bool abajo) {
    if (_abajo != abajo) setState(() => _abajo = abajo);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _cambiar(true),
      onPointerUp: (_) => _cambiar(false),
      onPointerCancel: (_) => _cambiar(false),
      child: AnimatedScale(
        scale: _abajo && !context.sinAnimaciones ? widget.escala : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
