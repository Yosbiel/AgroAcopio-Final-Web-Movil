import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Indicador de la cabecera: punto verde que late si hay conexión con el servidor, rojo si no.
class PuntoEnVivo extends StatefulWidget {
  final bool enLinea;
  const PuntoEnVivo({super.key, required this.enLinea});

  @override
  State<PuntoEnVivo> createState() => _PuntoEnVivoState();
}

// Controla el latido del punto: late solo cuando hay conexión.
class _PuntoEnVivoState extends State<PuntoEnVivo> with SingleTickerProviderStateMixin {
  late final AnimationController _control =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  // Solo late cuando hay conexión y el teléfono no pidió reducir el movimiento.
  void _sincronizar() {
    final latir = widget.enLinea && !context.sinAnimaciones;
    if (latir && !_control.isAnimating) {
      _control.repeat();
    } else if (!latir && _control.isAnimating) {
      _control.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sincronizar();
  }

  @override
  void didUpdateWidget(covariant PuntoEnVivo viejo) {
    super.didUpdateWidget(viejo);
    _sincronizar();
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final oscuro = context.oscuro;
    final color = widget.enLinea
        ? (oscuro ? const Color(0xFF4ADE80) : const Color(0xFF16A34A))
        : (oscuro ? const Color(0xFFF87171) : const Color(0xFFDC2626));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: oscuro ? Colors.white.withAlpha(36) : c.verde.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _control,
            builder: (context, _) {
              final onda = widget.enLinea ? _control.value : 0.0;
              return Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha(((1 - onda) * 150).round()),
                      spreadRadius: onda * 7,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          Text(
            widget.enLinea ? 'En vivo' : 'Sin conexión',
            style: TextStyle(color: oscuro ? Colors.white : c.tinta, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
