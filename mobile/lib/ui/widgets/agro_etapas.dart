import 'package:flutter/material.dart';
import '../../core/estados.dart';
import '../tema/tokens.dart';

// Barra con las etapas del lote: Anunciado → Recibido → En control → Aceptado.
// Si el lote fue rechazado o cancelado, el último paso cambia a esa etapa.
class BarraEtapas extends StatelessWidget {
  final String estado;
  const BarraEtapas({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final pasos = estado == 'cancelado'
        ? ['anunciado', 'cancelado']
        : ['anunciado', 'recibido', 'en_control', estado == 'rechazado' ? 'rechazado' : 'aceptado'];
    final actual = pasos.indexOf(estado);
    final n = pasos.length;

    // Color con el que avanza la línea: verde normalmente, rojo o gris si terminó mal.
    final colorLinea = (estado == 'rechazado' || estado == 'cancelado')
        ? colorDeEtapa(estado, context.oscuro)
        : c.verde;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Espacio.m, Espacio.l, Espacio.m, Espacio.m),
        child: LayoutBuilder(
          builder: (context, caja) {
            final celda = caja.maxWidth / n;
            return SizedBox(
              height: 62,
              child: Stack(
                children: [
                  // Línea de fondo y línea de avance.
                  Positioned(
                    left: celda / 2,
                    width: celda * (n - 1),
                    top: 14,
                    height: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.panel, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  Positioned(
                    left: celda / 2,
                    top: 14,
                    height: 3,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: celda * actual),
                      duration: context.sinAnimaciones ? Duration.zero : Mov.lento,
                      curve: Mov.curva,
                      builder: (context, ancho, _) => Container(
                        width: ancho,
                        decoration: BoxDecoration(
                          color: colorLinea,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < n; i++)
                        SizedBox(
                          width: celda,
                          child: _Paso(etapa: pasos[i], indice: i, actual: actual),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// Un paso de la barra de etapas: su círculo, su icono y su nombre.
class _Paso extends StatelessWidget {
  final String etapa;
  final int indice;
  final int actual;
  const _Paso({required this.etapa, required this.indice, required this.actual});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final hecho = indice < actual;
    final esActual = indice == actual;

    // Color del círculo según el paso.
    Color fondo;
    if (hecho) {
      fondo = c.verde;
    } else if (esActual) {
      fondo = (etapa == 'aceptado')
          ? c.verde
          : (etapa == 'rechazado' || etapa == 'cancelado')
              ? colorDeEtapa(etapa, context.oscuro)
              : c.ambar;
    } else {
      fondo = c.panel;
    }
    final conColor = hecho || esActual;
    final frente = !conColor
        ? c.suave
        : (ThemeData.estimateBrightnessForColor(fondo) == Brightness.dark
            ? Colors.white
            : const Color(0xFF05250F));

    Widget contenido;
    if (hecho || (esActual && etapa == 'aceptado')) {
      contenido = Icon(Icons.check_rounded, size: 18, color: frente);
    } else if (esActual && (etapa == 'rechazado' || etapa == 'cancelado')) {
      contenido = Icon(Icons.close_rounded, size: 18, color: frente);
    } else {
      contenido = Text('${indice + 1}',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: frente));
    }

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Anillo que se expande en el paso actual (solo si el lote sigue en proceso).
            if (esActual && fondo == c.ambar && !context.sinAnimaciones) _Onda(color: fondo),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
              child: contenido,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          etiquetaEtapa[etapa] ?? etapa,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: conColor ? FontWeight.w700 : FontWeight.w500,
            color: conColor ? c.tinta : c.suave,
          ),
        ),
      ],
    );
  }
}

// Anillo que crece y se desvanece una y otra vez detrás del paso actual.
class _Onda extends StatefulWidget {
  final Color color;
  const _Onda({required this.color});

  @override
  State<_Onda> createState() => _OndaState();
}

// Anima el anillo que late detrás del paso actual.
class _OndaState extends State<_Onda> with SingleTickerProviderStateMixin {
  late final AnimationController _control =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))..repeat();

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _control,
      builder: (context, _) {
        final t = _control.value;
        return Opacity(
          opacity: (1 - t) * 0.55,
          child: Transform.scale(
            scale: 1 + t * 0.9,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }
}
