import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Un botón de la barra inferior.
class DestinoNav {
  final IconData icono;
  final IconData iconoActivo;
  final String texto;
  const DestinoNav({required this.icono, required this.iconoActivo, required this.texto});
}

// Barra de navegación inferior: el botón activo se rellena de verde, como el menú de la web.
// El icono elegido da un salto elástico y los destinos con novedades muestran un punto ámbar.
class AgroNavegacion extends StatelessWidget {
  final int indice;
  final List<DestinoNav> destinos;
  final ValueChanged<int> alElegir;

  // Una marca por destino: true = hay algo nuevo que todavía no se vio.
  final List<bool> insignias;

  const AgroNavegacion({
    super.key,
    required this.indice,
    required this.destinos,
    required this.alElegir,
    this.insignias = const [],
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Container(
      decoration: BoxDecoration(
        color: c.tarjeta,
        border: Border(top: BorderSide(color: c.borde)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Espacio.m, Espacio.s, Espacio.m, Espacio.s),
          child: Row(
            children: [
              for (var i = 0; i < destinos.length; i++)
                Expanded(
                  child: _Elemento(
                    destino: destinos[i],
                    activo: i == indice,
                    insignia: i < insignias.length && insignias[i],
                    alTocar: () => alElegir(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Un botón de la barra inferior, con su icono, su texto y su punto de novedad.
class _Elemento extends StatelessWidget {
  final DestinoNav destino;
  final bool activo;
  final bool insignia;
  final VoidCallback alTocar;
  const _Elemento({
    required this.destino,
    required this.activo,
    required this.insignia,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final color = activo ? c.sobreVerde : c.suave;
    final anima = !context.sinAnimaciones;

    return Semantics(
      button: true,
      selected: activo,
      label: destino.texto,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: AnimatedContainer(
          duration: anima ? Mov.normal : Duration.zero,
          curve: Mov.curva,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: activo ? c.verde : Colors.transparent,
            borderRadius: BorderRadius.circular(Radios.medio),
            boxShadow: activo
                ? [BoxShadow(color: c.verde.withAlpha(70), blurRadius: 10, offset: const Offset(0, 4))]
                : const [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Al elegirlo, el icono crece desde pequeño con un rebote elástico.
                  TweenAnimationBuilder<double>(
                    key: ValueKey(activo),
                    tween: Tween<double>(begin: activo && anima ? 0.55 : 1, end: 1),
                    duration: activo && anima ? const Duration(milliseconds: 650) : Duration.zero,
                    curve: Curves.elasticOut,
                    builder: (context, escala, hijo) => Transform.scale(scale: escala, child: hijo),
                    child: Icon(activo ? destino.iconoActivo : destino.icono, size: 22, color: color),
                  ),
                  // Punto de "hay novedades".
                  Positioned(
                    right: -5,
                    top: -3,
                    child: AnimatedScale(
                      scale: insignia && !activo ? 1 : 0,
                      duration: anima ? Mov.normal : Duration.zero,
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: c.ambar,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.tarjeta, width: 2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                destino.texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
