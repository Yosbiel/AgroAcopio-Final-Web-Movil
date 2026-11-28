import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/evento.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/etiqueta_etapa.dart';
import 'detalle_lote_viewmodel.dart';
import '../widgets/toast_agro.dart';
import '../widgets/animaciones_agro.dart';

// Detalle de un lote: datos, línea de tiempo y botón para cancelar.
class DetalleLoteView extends StatelessWidget {
  final Lote lote;
  const DetalleLoteView({super.key, required this.lote});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => DetalleLoteViewModel(
        c.read<LotesRepository>(),
        c.read<ConexionService>(),
        lote,
      ),
      child: const _Contenido(),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido();

  // Pide confirmación antes de cancelar y avisa el resultado.
  Future<void> _cancelar(BuildContext context, DetalleLoteViewModel vm) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cancelar anuncio'),
        content: const Text('¿Seguro que quiere cancelar este anuncio? No se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (confirmado != true) return;
    final ok = await vm.cancelar();
    if (!context.mounted) return;
    mostrarToastAgro(context, ok ? 'Anuncio cancelado correctamente.' : vm.errorAccion, tipo: ok ? TipoToast.exito : TipoToast.error);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetalleLoteViewModel>();
    final lote = vm.lote;

    return Scaffold(
      appBar: AppBar(title: Text(lote.codigo)),
      body: Column(
        children: [
          if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => vm.cargar(silencioso: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(lote.productoNombre,
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      EtiquetaEtapa(etapa: lote.estado),
                    ],
                  ),
                  if (vm.error.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(vm.error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 12),
                  EntradaAgro(child: _Datos(lote: lote)),
                  const SizedBox(height: 16),
                  Text('Línea de tiempo', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  EntradaAgro(demora: const Duration(milliseconds: 100), child: _LineaDeTiempo(eventos: vm.eventos, sinConexion: vm.desactualizado)),
                  if (lote.puedeCancelar) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: vm.puedeCancelar ? () => _cancelar(context, vm) : null,
                      icon: const Icon(Icons.cancel_outlined),
                      label: Text(vm.cancelando ? 'Cancelando…' : 'Cancelar anuncio'),
                    ),
                    if (vm.sinConexion)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text('Sin conexión: no se puede cancelar ahora.',
                            style: TextStyle(fontSize: 12.5)),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta con los datos del lote. Los datos del pesaje solo aparecen cuando existen.
class _Datos extends StatelessWidget {
  final Lote lote;
  const _Datos({required this.lote});

  @override
  Widget build(BuildContext context) {
    final factor = ((factorCalidad[lote.calidad] ?? 0) * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _Fila('Cantidad estimada', fmtKg(lote.cantidadEstimada)),
            _Fila('Llegada prevista', fmtDia(lote.fechaPrevista)),
            if (lote.fuePesado) ...[
              _Fila('Recibido', fmtFechaHora(lote.fechaRecepcion)),
              _Fila('Peso bruto', fmtKg(lote.pesoBruto)),
              _Fila('Peso del recipiente', fmtKg(lote.pesoRecipiente)),
              _Fila('Peso neto', fmtKg(lote.pesoNeto)),
              _Fila('Vence', fmtDia(lote.vencimiento)),
            ],
            if (lote.estaAceptado) ...[
              _Fila('Calidad', '${lote.calidad} (paga el $factor %)'),
              _Fila('Precio por kilo', fmtDinero(lote.precioKg)),
              _Fila('Valor del lote', fmtDinero(lote.valor)),
            ],
            if (lote.estaRechazado) _Fila('Motivo del rechazo', lote.motivoRechazo),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;
  const _Fila(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(etiqueta, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}

// Lista vertical de los cambios de etapa con su fecha.
class _LineaDeTiempo extends StatelessWidget {
  final List<Evento> eventos;
  final bool sinConexion;
  const _LineaDeTiempo({required this.eventos, required this.sinConexion});

  @override
  Widget build(BuildContext context) {
    if (eventos.isEmpty) {
      return Text(sinConexion
          ? 'La línea de tiempo no está disponible sin conexión.'
          : 'Todavía no hay movimientos.');
    }
    return Column(
      children: [
        for (var i = 0; i < eventos.length; i++)
          _Paso(evento: eventos[i], ultimo: i == eventos.length - 1),
      ],
    );
  }
}

class _Paso extends StatelessWidget {
  final Evento evento;
  final bool ultimo;
  const _Paso({required this.evento, required this.ultimo});

  @override
  Widget build(BuildContext context) {
    final color = colorEtapa[evento.estadoNuevo] ?? Colors.grey;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                if (!ultimo) Expanded(child: Container(width: 2, color: Colors.grey.shade300)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiquetaEtapa[evento.estadoNuevo] ?? evento.estadoNuevo,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    fmtFechaHora(evento.creado),
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
