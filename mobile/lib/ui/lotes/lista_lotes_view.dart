import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../sesion_viewmodel.dart';
import '../tema/iconos_etapa.dart';
import '../tema/rutas.dart';
import '../tema/tokens.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/etiqueta_etapa.dart';
import '../widgets/presionable.dart';
import 'anunciar_view.dart';
import 'detalle_lote_view.dart';
import 'lista_lotes_viewmodel.dart';

// Pestaña "Mis lotes".
class ListaLotesView extends StatelessWidget {
  const ListaLotesView({super.key});

  @override
  Widget build(BuildContext context) {
    final productorId = context.read<SesionViewModel>().sesion!.productorId;
    return ChangeNotifierProvider(
      create: (c) => ListaLotesViewModel(
        c.read<LotesRepository>(),
        productorId,
        c.read<ConexionService>(),
      ),
      child: const _Contenido(),
    );
  }
}

// Contenido de "Mis lotes": buscador, filtros, lista y botón de anunciar.
class _Contenido extends StatefulWidget {
  const _Contenido();

  @override
  State<_Contenido> createState() => _ContenidoState();
}

// Controla el buscador y el botón flotante que se encoge al bajar por la lista.
class _ContenidoState extends State<_Contenido> {
  final _buscador = TextEditingController();

  // El botón flotante se encoge a solo icono cuando se baja por la lista y vuelve a crecer al subir.
  bool _extendido = true;

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  void _limpiar(ListaLotesViewModel vm) {
    _buscador.clear();
    vm.limpiarFiltros();
  }

  Future<void> _anunciar(ListaLotesViewModel vm) async {
    await Navigator.push(context, rutaAgro(const AnunciarView()));
    vm.cargar(silencioso: true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListaLotesViewModel>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
          Padding(
            padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.m, Espacio.l, Espacio.xs),
            child: TextField(
              controller: _buscador,
              onChanged: vm.buscar,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar por código o producto',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _buscador.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Borrar búsqueda',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _buscador.clear();
                          vm.buscar('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          _Filtros(vm: vm),
          Expanded(
            child: NotificationListener<UserScrollNotification>(
              onNotification: (n) {
                if (n.direction == ScrollDirection.reverse && _extendido) {
                  setState(() => _extendido = false);
                } else if (n.direction == ScrollDirection.forward && !_extendido) {
                  setState(() => _extendido = true);
                }
                return false;
              },
              child: _Cuerpo(vm: vm, alLimpiar: () => _limpiar(vm), alAnunciar: () => _anunciar(vm)),
            ),
          ),
        ],
      ),
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: context.sinAnimaciones ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.elasticOut,
        builder: (context, escala, hijo) => Transform.scale(scale: escala, child: hijo),
        child: FloatingActionButton.extended(
          isExtended: _extendido,
          onPressed: vm.puedeAnunciar ? () => _anunciar(vm) : null,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Anunciar entrega'),
        ),
      ),
    );
  }
}

// Fila de botones para filtrar por etapa.
class _Filtros extends StatelessWidget {
  final ListaLotesViewModel vm;
  const _Filtros({required this.vm});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    Widget chip(String texto, String? etapa) {
      final elegido = vm.etapa == etapa;
      return Padding(
        padding: const EdgeInsets.only(right: Espacio.s),
        child: ChoiceChip(
          showCheckmark: false,
          label: Text(texto),
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: elegido ? FontWeight.w800 : FontWeight.w600,
            color: elegido ? c.verde : c.tinta,
          ),
          selected: elegido,
          onSelected: (_) => vm.filtrar(etapa),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.s),
      child: Row(
        children: [
          chip('Todos', null),
          for (final e in etapas) chip(etiquetaEtapa[e] ?? e, e),
        ],
      ),
    );
  }
}

// Muestra la lista de lotes, o el estado de carga, error o vacío que corresponda.
class _Cuerpo extends StatelessWidget {
  final ListaLotesViewModel vm;
  final VoidCallback alLimpiar;
  final VoidCallback alAnunciar;
  const _Cuerpo({required this.vm, required this.alLimpiar, required this.alAnunciar});

  @override
  Widget build(BuildContext context) {
    if (vm.cargando && !vm.hayLotes) return const CargaAgro();

    if (vm.error.isNotEmpty && !vm.hayLotes) {
      return EstadoVacio(
        icono: Icons.cloud_off_rounded,
        titulo: 'No se pudieron cargar los lotes',
        mensaje: vm.error,
        textoAccion: 'Reintentar',
        onAccion: vm.cargar,
      );
    }

    final lotes = vm.lotes;

    // Tirar de la lista hacia abajo vuelve a cargar los datos.
    return RefreshIndicator(
      onRefresh: () => vm.cargar(silencioso: true),
      child: lotes.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: Espacio.xxl),
                if (vm.hayFiltros)
                  EstadoVacio(
                    icono: Icons.search_off_rounded,
                    titulo: 'No hay lotes con ese filtro',
                    mensaje: 'Pruebe con otra etapa o con otra búsqueda.',
                    textoAccion: 'Quitar filtros',
                    onAccion: alLimpiar,
                  )
                else
                  EstadoVacio(
                    icono: Icons.inventory_2_rounded,
                    titulo: 'Aún no tiene lotes',
                    mensaje: 'Anuncie su primera entrega y aquí podrá seguirla paso a paso.',
                    textoAccion: vm.puedeAnunciar ? 'Anunciar entrega' : null,
                    onAccion: vm.puedeAnunciar ? alAnunciar : null,
                  ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.xs, Espacio.l, 96),
              itemCount: lotes.length,
              itemBuilder: (context, i) => EntradaAgro(
                key: ValueKey(lotes[i].id),
                demora: Duration(milliseconds: 45 * math.min(i, 6)),
                child: _TarjetaLote(lote: lotes[i]),
              ),
            ),
    );
  }
}

// Tarjeta de un lote. Parpadea cuando su etapa cambia mientras la pantalla está abierta.
class _TarjetaLote extends StatefulWidget {
  final Lote lote;
  const _TarjetaLote({required this.lote});

  @override
  State<_TarjetaLote> createState() => _TarjetaLoteState();
}

// Controla el parpadeo de la tarjeta cuando cambia la etapa del lote.
class _TarjetaLoteState extends State<_TarjetaLote> with SingleTickerProviderStateMixin {
  // Empieza terminado (value: 1); solo "parpadea" cuando la etapa cambia con la pantalla abierta.
  late final AnimationController _parpadeo =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600), value: 1);

  @override
  void didUpdateWidget(covariant _TarjetaLote viejo) {
    super.didUpdateWidget(viejo);
    if (viejo.lote.estado != widget.lote.estado && !context.sinAnimaciones) {
      _parpadeo.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _parpadeo.dispose();
    super.dispose();
  }

  // Si ya fue pesado se muestra el neto; si no, la cantidad estimada.
  String get _detalle {
    final lote = widget.lote;
    if (lote.fuePesado) {
      return 'Neto ${fmtKg(lote.pesoNeto)} · recibido ${fmtDia(lote.fechaRecepcion)}';
    }
    return 'Estimado ${fmtKg(lote.cantidadEstimada)} · llegada ${fmtDia(lote.fechaPrevista)}';
  }

  @override
  Widget build(BuildContext context) {
    final lote = widget.lote;
    final c = context.agro;
    final color = colorDeEtapa(lote.estado, context.oscuro);
    return Presionable(
      escala: 0.98,
      child: AnimatedBuilder(
        animation: _parpadeo,
        builder: (context, hijo) {
          // Un resplandor ámbar que se desvanece sobre la tarjeta.
          final fuerza = 1 - Curves.easeOut.transform(_parpadeo.value);
          return Card(
            color: Color.alphaBlend(c.ambar.withAlpha((110 * fuerza).round()), c.tarjeta),
            child: hijo,
          );
        },
        child: InkWell(
          onTap: () => Navigator.push(context, rutaAgro(DetalleLoteView(lote: lote))),
          child: Padding(
            padding: const EdgeInsets.all(Espacio.m + 2),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withAlpha(34),
                    borderRadius: BorderRadius.circular(Radios.medio),
                  ),
                  child: Icon(iconoDeEtapa(lote.estado), color: color),
                ),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lote.productoNombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(lote.codigo,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.verde)),
                      const SizedBox(height: 2),
                      Text(_detalle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: c.suave)),
                    ],
                  ),
                ),
                const SizedBox(width: Espacio.s),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    EtiquetaEtapa(etapa: lote.estado),
                    const SizedBox(height: 6),
                    Icon(Icons.chevron_right_rounded, color: c.suave),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
