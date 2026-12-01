import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Hace que su contenido aparezca subiendo un poco y apareciendo (con una demora opcional,
// para que las listas entren una fila tras otra). Si el teléfono pidió reducir el movimiento,
// muestra el contenido tal cual.
class EntradaAgro extends StatefulWidget {
  final Widget child;
  final Duration demora;
  const EntradaAgro({super.key, required this.child, this.demora = Duration.zero});

  @override
  State<EntradaAgro> createState() => _EntradaAgroState();
}

// Controla la animación de entrada: desvanecido, deslizamiento y escala.
class _EntradaAgroState extends State<EntradaAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _control =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  // El desvanecido no puede pasarse de 1, pero el movimiento sí puede "rebotar" un poco.
  late final Animation<double> _suave = CurvedAnimation(parent: _control, curve: Curves.easeOut);
  late final Animation<double> _rebote = CurvedAnimation(parent: _control, curve: Curves.easeOutBack);

  @override
  void initState() {
    super.initState();
    if (widget.demora == Duration.zero) {
      _control.forward();
    } else {
      Future.delayed(widget.demora, () {
        if (mounted) _control.forward();
      });
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.sinAnimaciones) return widget.child;
    return FadeTransition(
      opacity: _suave,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(_rebote),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(_rebote),
          child: widget.child,
        ),
      ),
    );
  }
}

// Brillo que recorre su contenido mientras algo carga (efecto "esqueleto").
class BrilloAgro extends StatefulWidget {
  final Widget child;
  const BrilloAgro({super.key, required this.child});

  @override
  State<BrilloAgro> createState() => _BrilloAgroState();
}

// Mueve el brillo que recorre el esqueleto de carga.
class _BrilloAgroState extends State<BrilloAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _control =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.sinAnimaciones) return widget.child;
    return AnimatedBuilder(
      animation: _control,
      child: widget.child,
      builder: (context, hijo) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (caja) {
          final x = -1.0 + _control.value * 3.0;
          return LinearGradient(
            begin: Alignment(x - 1, 0),
            end: Alignment(x, 0),
            colors: [Colors.white.withAlpha(0), Colors.white.withAlpha(120), Colors.white.withAlpha(0)],
          ).createShader(caja);
        },
        child: hijo,
      ),
    );
  }
}

// Esqueleto de carga: tres tarjetas grises con brillo.
class CargaAgro extends StatelessWidget {
  const CargaAgro({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return BrilloAgro(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(Espacio.l),
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              height: 84,
              margin: const EdgeInsets.only(bottom: Espacio.m),
              decoration: BoxDecoration(
                color: c.panel,
                borderRadius: BorderRadius.circular(Radios.grande),
              ),
            ),
        ],
      ),
    );
  }
}

// Número que "cuenta" desde 0 hasta su valor (y entre valores cuando cambia).
class ContadorAgro extends StatelessWidget {
  final double valor;
  final String Function(double) formato;
  final TextStyle? estilo;

  const ContadorAgro({super.key, required this.valor, required this.formato, this.estilo});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: valor),
      duration: context.sinAnimaciones ? Duration.zero : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(formato(v), style: estilo),
    );
  }
}
