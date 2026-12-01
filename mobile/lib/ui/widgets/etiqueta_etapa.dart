import 'package:flutter/material.dart';
import '../../core/estados.dart';
import '../tema/tokens.dart';

// Pastilla de color con el nombre de la etapa del lote.
// Cuando la etapa cambia (por ejemplo, desde el centro) hace un pequeño "pop".
class EtiquetaEtapa extends StatefulWidget {
  final String etapa;
  const EtiquetaEtapa({super.key, required this.etapa});

  @override
  State<EtiquetaEtapa> createState() => _EtiquetaEtapaState();
}

// Controla el pequeño "pop" de la etiqueta cuando la etapa cambia.
class _EtiquetaEtapaState extends State<EtiquetaEtapa> with SingleTickerProviderStateMixin {
  late final AnimationController _pop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _escala = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.25), weight: 35),
    TweenSequenceItem(tween: Tween<double>(begin: 1.25, end: 1), weight: 65),
  ]).animate(CurvedAnimation(parent: _pop, curve: Curves.easeOut));

  @override
  void didUpdateWidget(covariant EtiquetaEtapa viejo) {
    super.didUpdateWidget(viejo);
    if (viejo.etapa != widget.etapa && !context.sinAnimaciones) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = colorDeEtapa(widget.etapa, context.oscuro);
    return ScaleTransition(
      scale: _escala,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(40),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Text(
          etiquetaEtapa[widget.etapa] ?? widget.etapa,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
