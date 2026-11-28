import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Botón cuadrado con un icono. Sirve para la cabecera (tema, menú, volver) y para acciones pequeñas.
class BotonCuadrado extends StatelessWidget {
  final IconData icono;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool sobreCabecera;

  const BotonCuadrado({
    super.key,
    required this.icono,
    this.onTap,
    this.tooltip,
    this.sobreCabecera = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final fondo = sobreCabecera ? Colors.white.withAlpha(36) : c.panel;
    final color = sobreCabecera ? Colors.white : c.verde;

    // El área táctil es de 48, aunque el cuadrado se ve de 40.
    final boton = InkResponse(
      onTap: onTap,
      radius: 26,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(Radios.chico),
            ),
            child: Icon(icono, size: 22, color: color),
          ),
        ),
      ),
    );

    if (tooltip == null) return boton;
    return Tooltip(message: tooltip!, child: boton);
  }
}
