import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../sesion_viewmodel.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/etiqueta_etapa.dart';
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

class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListaLotesViewModel>();
    return Scaffold(
      body: Column(
        children: [
          if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
          _ResumenLotes(total: vm.lotes.length),
          _Filtros(vm: vm),
          Expanded(child: _Cuerpo(vm: vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.puedeAnunciar
            ? () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnunciarView()),
                );
                vm.cargar(silencioso: true);
              }
            : null,
        icon: const Icon(Icons.add),
        label: const Text('Anunciar entrega'),
      ),
    );
  }
}


// Resumen visual que ayuda a ubicar rápidamente la lista de entregas.
class _ResumenLotes extends StatelessWidget {
  final int total;
  const _ResumenLotes({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F3D22), Color(0xFF22A05A)]),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tus entregas', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 5),
          Text('$total ${total == 1 ? 'lote' : 'lotes'} en pantalla', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 4),
          const Text('Consulta el estado de cada entrega', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ])),
        Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 30)),
      ]),
    );
  }
}

// Fila de botones para filtrar por etapa.
class _Filtros extends StatelessWidget {
  final ListaLotesViewModel vm;
  const _Filtros({required this.vm});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todos'),
              selected: vm.etapa == null,
              onSelected: (_) => vm.filtrar(null),
            ),
          ),
          for (final e in etapas)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(etiquetaEtapa[e] ?? e),
                selected: vm.etapa == e,
                onSelected: (_) => vm.filtrar(e),
              ),
            ),
        ],
      ),
    );
  }
}

class _Cuerpo extends StatelessWidget {
  final ListaLotesViewModel vm;
  const _Cuerpo({required this.vm});

  @override
  Widget build(BuildContext context) {
    if (vm.cargando && vm.lotes.isEmpty) {
      return const CargaAgro();
    }
    if (vm.error.isNotEmpty && vm.lotes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: vm.cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }
    // Al tirar de la lista hacia abajo se vuelve a cargar.
    return RefreshIndicator(
      onRefresh: () => vm.cargar(silencioso: true),
      child: vm.lotes.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('No hay lotes para mostrar.')),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
              itemCount: vm.lotes.length,
              itemBuilder: (context, i) => EntradaAgro(demora: Duration(milliseconds: i < 5 ? i * 45 : 0), child: _TarjetaLote(lote: vm.lotes[i])),
            ),
    );
  }
}

class _TarjetaLote extends StatelessWidget {
  final Lote lote;
  const _TarjetaLote({required this.lote});

  // Si ya fue pesado se muestra el neto; si no, la cantidad estimada.
  String get _detalle {
    if (lote.fuePesado) {
      return 'Neto ${fmtKg(lote.pesoNeto)} · recibido ${fmtDia(lote.fechaRecepcion)}';
    }
    return 'Estimado ${fmtKg(lote.cantidadEstimada)} · llegada ${fmtDia(lote.fechaPrevista)}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Icon(Icons.agriculture_outlined, color: Theme.of(context).colorScheme.primary)),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetalleLoteView(lote: lote)),
        ),
        title: Text('${lote.codigo} · ${lote.productoNombre}', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(_detalle),
        trailing: EtiquetaEtapa(etapa: lote.estado),
      ),
    );
  }
}
