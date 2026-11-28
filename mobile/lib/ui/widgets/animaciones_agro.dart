import 'package:flutter/material.dart';

// Entrada ligera para contenido; se mantiene discreta y no bloquea interacción.
class EntradaAgro extends StatefulWidget {
  final Widget child;
  final Duration demora;
  const EntradaAgro({super.key, required this.child, this.demora = Duration.zero});
  @override
  State<EntradaAgro> createState() => _EntradaAgroState();
}
class _EntradaAgroState extends State<EntradaAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final Animation<double> _opacidad = CurvedAnimation(parent: _control, curve: Curves.easeOut);
  late final Animation<Offset> _desplazamiento = Tween(begin: const Offset(0, .035), end: Offset.zero).animate(CurvedAnimation(parent: _control, curve: Curves.easeOutCubic));
  @override void initState() { super.initState(); Future.delayed(widget.demora, () { if (mounted) _control.forward(); }); }
  @override void dispose() { _control.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => FadeTransition(opacity: _opacidad, child: SlideTransition(position: _desplazamiento, child: widget.child));
}

// Brillo deslizante reutilizable para estados de carga.
class BrilloAgro extends StatefulWidget {
  final Widget child;
  const BrilloAgro({super.key, required this.child});
  @override State<BrilloAgro> createState() => _BrilloAgroState();
}
class _BrilloAgroState extends State<BrilloAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(vsync: this, duration: const Duration(milliseconds: 1450))..repeat();
  @override void dispose() { _control.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final base = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1D3A29) : const Color(0xFFE8F2EB);
    return AnimatedBuilder(animation: _control, builder: (context, _) => ShaderMask(shaderCallback: (bounds) => LinearGradient(begin: Alignment(-1.5 + 3 * _control.value, 0), end: Alignment(-.5 + 3 * _control.value, 0), colors: [base, base.withOpacity(.55), base]).createShader(bounds), blendMode: BlendMode.srcATop, child: widget.child));
  }
}

class CargaAgro extends StatelessWidget {
  const CargaAgro({super.key});
  @override Widget build(BuildContext context) {
    return BrilloAgro(child: Column(children: List.generate(3, (i) {
      return Container(height: 82, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7), decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1D3A29) : const Color(0xFFE8F2EB), borderRadius: BorderRadius.circular(18)));
    })));
  }
}
