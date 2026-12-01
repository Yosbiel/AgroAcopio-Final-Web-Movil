import 'package:flutter/material.dart';
import '../tema/rutas.dart';
import '../tema/tokens.dart';

// Tipos de aviso: éxito, error, aviso e información. Cada uno tiene su color e icono.
enum TipoToast { exito, error, aviso, info }

// Aviso breve que cae desde arriba con un pequeño rebote, lleva una barra de tiempo,
// se puede quitar deslizándolo o tocándolo, y se va solo.
void mostrarToastAgro(
  BuildContext context,
  String mensaje, {
  TipoToast tipo = TipoToast.info,
  IconData? icono,
  Duration duracion = const Duration(milliseconds: 4200),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true) ?? navegadorKey.currentState?.overlay;
  _Gestor.mostrar(overlay, mensaje, tipo, icono, duracion);
}

// Igual que el anterior, pero sin necesitar un `context` (se usa para los cambios que llegan del servidor).
void mostrarToastGlobal(
  String mensaje, {
  TipoToast tipo = TipoToast.info,
  IconData? icono,
  Duration duracion = const Duration(milliseconds: 5200),
}) {
  _Gestor.mostrar(navegadorKey.currentState?.overlay, mensaje, tipo, icono, duracion);
}

// Datos de un aviso que se está mostrando: su id, texto, tipo, icono y duración.
class _DatosToast {
  final int id;
  final String mensaje;
  final TipoToast tipo;
  final IconData? icono;
  final Duration duracion;
  const _DatosToast(this.id, this.mensaje, this.tipo, this.icono, this.duracion);
}

// Lleva la cuenta de los avisos que se están mostrando (máximo 3 a la vez).
class _Gestor {
  static OverlayEntry? _entrada;
  static final List<_DatosToast> _activos = [];
  static final ValueNotifier<int> _cambio = ValueNotifier<int>(0);
  static int _siguiente = 0;

  static void mostrar(OverlayState? overlay, String mensaje, TipoToast tipo, IconData? icono, Duration duracion) {
    if (overlay == null) return;
    _activos.add(_DatosToast(_siguiente++, mensaje, tipo, icono, duracion));
    if (_activos.length > 3) _activos.removeAt(0);
    if (_entrada == null) {
      _entrada = OverlayEntry(builder: (_) => const _ContenedorToasts());
      overlay.insert(_entrada!);
    }
    _cambio.value++;
  }

  static void quitar(int id) {
    _activos.removeWhere((t) => t.id == id);
    if (_activos.isEmpty) {
      _entrada?.remove();
      _entrada = null;
    }
    _cambio.value++;
  }
}

// Columna de avisos que se dibuja arriba de la pantalla.
class _ContenedorToasts extends StatelessWidget {
  const _ContenedorToasts();

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.of(context).padding.top + 8;
    return Positioned(
      top: arriba,
      left: 12,
      right: 12,
      child: Material(
        type: MaterialType.transparency,
        child: ValueListenableBuilder<int>(
          valueListenable: _Gestor._cambio,
          builder: (context, _, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in _Gestor._activos)
                Padding(
                  key: ValueKey(t.id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Toast(datos: t),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Un aviso concreto: entra con rebote, lleva barra de tiempo y se va solo.
class _Toast extends StatefulWidget {
  final _DatosToast datos;
  const _Toast({required this.datos});

  @override
  State<_Toast> createState() => _ToastState();
}

// Controla la entrada, la barra de tiempo y el cierre del aviso.
class _ToastState extends State<_Toast> with TickerProviderStateMixin {
  late final AnimationController _entrada =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _rebote = CurvedAnimation(
    parent: _entrada,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeIn,
  );
  late final AnimationController _cuenta =
      AnimationController(vsync: this, duration: widget.datos.duracion);
  bool _cerrando = false;

  @override
  void initState() {
    super.initState();
    _entrada.forward();
    _cuenta.forward();
    _cuenta.addStatusListener((estado) {
      if (estado == AnimationStatus.completed) _cerrar();
    });
  }

  // Se va hacia arriba y luego se quita de la lista.
  Future<void> _cerrar() async {
    if (_cerrando) return;
    _cerrando = true;
    if (mounted) await _entrada.reverse();
    _Gestor.quitar(widget.datos.id);
  }

  @override
  void dispose() {
    _entrada.dispose();
    _cuenta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final tipo = widget.datos.tipo;
    final color = switch (tipo) {
      TipoToast.exito => c.verde,
      TipoToast.error => c.malo,
      TipoToast.aviso => c.ambar,
      TipoToast.info => const Color(0xFF3B82F6),
    };
    final icono = widget.datos.icono ??
        switch (tipo) {
          TipoToast.exito => Icons.check_circle_rounded,
          TipoToast.error => Icons.error_rounded,
          TipoToast.aviso => Icons.notifications_active_rounded,
          TipoToast.info => Icons.info_rounded,
        };

    return AnimatedBuilder(
      animation: _entrada,
      builder: (context, hijo) {
        final aparece = _entrada.value.clamp(0.0, 1.0).toDouble();
        return Opacity(
          opacity: aparece,
          child: Transform.translate(offset: Offset(0, -70 * (1 - _rebote.value)), child: hijo),
        );
      },
      child: Dismissible(
        key: ValueKey('desliza${widget.datos.id}'),
        direction: DismissDirection.horizontal,
        onDismissed: (_) => _Gestor.quitar(widget.datos.id),
        child: GestureDetector(
          onTap: _cerrar,
          child: Material(
            color: c.tarjeta,
            elevation: 8,
            shadowColor: Colors.black54,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radios.grande),
              side: BorderSide(color: c.borde),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Espacio.m, Espacio.m, Espacio.m, Espacio.s),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withAlpha(36),
                          borderRadius: BorderRadius.circular(Radios.chico),
                        ),
                        child: Icon(icono, color: color, size: 22),
                      ),
                      const SizedBox(width: Espacio.m),
                      Expanded(
                        child: Text(
                          widget.datos.mensaje,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3, color: c.tinta),
                        ),
                      ),
                    ],
                  ),
                ),
                // Barra que se va vaciando: es lo que falta para que el aviso desaparezca.
                AnimatedBuilder(
                  animation: _cuenta,
                  builder: (context, _) => Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 1 - _cuenta.value,
                      child: Container(height: 3, color: color),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
