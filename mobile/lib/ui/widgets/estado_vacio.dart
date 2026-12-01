import 'package:flutter/material.dart';
import '../tema/tokens.dart';
import 'agro_boton.dart';

// Pantalla "no hay nada aquí": icono que flota suavemente, un mensaje y, si hace falta, un botón.
class EstadoVacio extends StatefulWidget {
  final IconData icono;
  final String titulo;
  final String? mensaje;
  final String? textoAccion;
  final VoidCallback? onAccion;

  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    this.mensaje,
    this.textoAccion,
    this.onAccion,
  });

  @override
  State<EstadoVacio> createState() => _EstadoVacioState();
}

// Controla la animación de flotación del icono.
class _EstadoVacioState extends State<EstadoVacio> with SingleTickerProviderStateMixin {
  late final AnimationController _flota =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.sinAnimaciones) {
      _flota.stop();
    } else if (!_flota.isAnimating) {
      _flota.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _flota.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.xxl + 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _flota,
              builder: (context, hijo) => Transform.translate(
                offset: Offset(0, -6 * Curves.easeInOut.transform(_flota.value)),
                child: hijo,
              ),
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: c.panel,
                  borderRadius: BorderRadius.circular(Radios.hoja),
                ),
                child: Icon(widget.icono, size: 38, color: c.verde),
              ),
            ),
            const SizedBox(height: Espacio.l),
            Text(widget.titulo,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            if (widget.mensaje != null) ...[
              const SizedBox(height: Espacio.s),
              Text(widget.mensaje!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, height: 1.4, color: c.suave)),
            ],
            if (widget.textoAccion != null) ...[
              const SizedBox(height: Espacio.xl),
              AgroBoton(
                texto: widget.textoAccion!,
                tipo: TipoBoton.secundario,
                expandido: false,
                onPressed: widget.onAccion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
