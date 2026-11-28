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
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: Colors.white,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      flexibleSpace: DecoratedBox(decoration: BoxDecoration(gradient: c.cabecera)),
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
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          if (subtitulo != null)
            Text(
              subtitulo!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: Colors.white.withAlpha(200)),
            ),
        ],
      ),
      actions: [...acciones, const SizedBox(width: Espacio.s)],
    );
  }
}
