import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Botón cuadrado con un icono para la cabecera (tema, menú, volver).
// Se adapta al tema: sobre la cabecera oscura es blanco translúcido y sobre la clara es verde suave.
class BotonCuadrado extends StatelessWidget {
  final IconData icono;
  final VoidCallback? onTap;
  final String? tooltip;

  const BotonCuadrado({
    super.key,
    required this.icono,
    this.onTap,
    this.tooltip,
    // Se conserva por compatibilidad con las pantallas anteriores; ya no hace falta.
    bool sobreCabecera = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final oscuro = context.oscuro;
    final fondo = oscuro ? Colors.white.withAlpha(36) : c.verde.withAlpha(26);
    final color = oscuro ? Colors.white : c.verde;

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
