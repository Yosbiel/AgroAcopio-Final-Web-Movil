import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tema/tokens.dart';
import 'boton_cuadrado.dart';

// Cabecera de todas las pantallas: degradado verde, título, subtítulo y botones cuadrados.
class AgroAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titulo;
  final String? subtitulo;
  final List<Widget> acciones;
  final bool atras;

  const AgroAppBar({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acciones = const [],
    this.atras = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(subtitulo == null ? 64 : 76);

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final oscuro = context.oscuro;

    // Tema oscuro: cabecera verde oscura con texto blanco.
    // Tema claro: cabecera clara con texto oscuro (y los iconos de la barra de estado también oscuros).
    final Gradient fondo = oscuro
        ? c.cabecera
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.tarjeta, c.panel],
          );
    final frente = oscuro ? Colors.white : c.tinta;
    final secundario = oscuro ? Colors.white.withAlpha(200) : c.suave;
    final barraEstado = (oscuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent);

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: frente,
      systemOverlayStyle: barraEstado,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: fondo,
          border: oscuro ? null : Border(bottom: BorderSide(color: c.borde)),
        ),
      ),
      leadingWidth: atras ? 64 : 0,
      leading: atras
          ? Center(
              child: BotonCuadrado(
                icono: Icons.arrow_back_rounded,
                tooltip: 'Volver',
                onTap: () => Navigator.maybePop(context),
              ),
            )
          : null,
      titleSpacing: atras ? 0 : Espacio.l,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: frente),
          ),
          if (subtitulo != null)
            Text(
              subtitulo!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: secundario),
            ),
        ],
      ),
      actions: [...acciones, const SizedBox(width: Espacio.s)],
    );
  }
}
