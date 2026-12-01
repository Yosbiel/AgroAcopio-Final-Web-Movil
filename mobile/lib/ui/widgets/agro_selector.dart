import 'package:flutter/material.dart';
import '../tema/tokens.dart';

// Una opción de la lista: el valor que se guarda y el texto que se ve.
class OpcionAgro<T> {
  final T valor;
  final String texto;
  final String? detalle;
  const OpcionAgro(this.valor, this.texto, {this.detalle});
}

// Selector propio: se ve como un campo y al tocarlo abre una hoja inferior con las opciones.
// Reemplaza al desplegable por defecto de Android.
class AgroSelector<T> extends StatelessWidget {
  final String etiqueta;
  final String placeholder;
  final T? valor;
  final List<OpcionAgro<T>> opciones;
  final ValueChanged<T> onChanged;
  final String? error;
  final bool habilitado;

  const AgroSelector({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.onChanged,
    this.placeholder = 'Seleccione…',
    this.valor,
    this.error,
    this.habilitado = true,
  });

  OpcionAgro<T>? get _elegida {
    for (final o in opciones) {
      if (o.valor == valor) return o;
    }
    return null;
  }

  Future<void> _abrir(BuildContext context) async {
    final elegido = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _HojaOpciones<T>(titulo: etiqueta, opciones: opciones, valor: valor),
    );
    if (elegido != null) onChanged(elegido);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final elegida = _elegida;
    final hayError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.suave)),
        const SizedBox(height: 6),
        Material(
          color: c.panel,
          borderRadius: BorderRadius.circular(Radios.medio),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radios.medio),
            onTap: habilitado && opciones.isNotEmpty ? () => _abrir(context) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radios.medio),
                border: hayError ? Border.all(color: c.malo, width: 1.5) : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      elegida?.texto ?? placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        color: elegida == null ? c.suave : c.tinta,
                      ),
                    ),
                  ),
                  Icon(Icons.expand_more_rounded, color: c.suave),
                ],
              ),
            ),
          ),
        ),
        if (hayError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline_rounded, size: 16, color: c.malo),
                const SizedBox(width: 6),
                Expanded(child: Text(error!, style: TextStyle(fontSize: 12.5, color: c.malo))),
              ],
            ),
          ),
      ],
    );
  }
}

// Hoja inferior con la lista de opciones; el elegido se marca con una palomita.
class _HojaOpciones<T> extends StatelessWidget {
  final String titulo;
  final List<OpcionAgro<T>> opciones;
  final T? valor;
  const _HojaOpciones({required this.titulo, required this.opciones, required this.valor});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Espacio.xl, 0, Espacio.xl, Espacio.s),
              child: Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(Espacio.m, 0, Espacio.m, Espacio.l),
                children: [
                  for (final o in opciones)
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
                      selected: o.valor == valor,
                      selectedTileColor: c.verde.withAlpha(30),
                      title: Text(o.texto, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: o.detalle == null ? null : Text(o.detalle!),
                      trailing: o.valor == valor ? Icon(Icons.check_rounded, color: c.verde) : null,
                      onTap: () => Navigator.pop(context, o.valor),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
