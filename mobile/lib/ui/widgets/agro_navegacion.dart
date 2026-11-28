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
class AgroNavegacion extends StatelessWidget {
  final int indice;
  final List<DestinoNav> destinos;
  final ValueChanged<int> alElegir;

  const AgroNavegacion({
    super.key,
    required this.indice,
    required this.destinos,
    required this.alElegir,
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

class _Elemento extends StatelessWidget {
  final DestinoNav destino;
  final bool activo;
  final VoidCallback alTocar;
  const _Elemento({required this.destino, required this.activo, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final color = activo ? c.sobreVerde : c.suave;
    return Semantics(
      button: true,
      selected: activo,
      label: destino.texto,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: AnimatedContainer(
          duration: context.sinAnimaciones ? Duration.zero : Mov.normal,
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
              Icon(activo ? destino.iconoActivo : destino.icono, size: 22, color: color),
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
