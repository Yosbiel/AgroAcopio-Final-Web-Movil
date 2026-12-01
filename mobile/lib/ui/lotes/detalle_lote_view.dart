import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/evento.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../tema/tokens.dart';
import '../widgets/agro_app_bar.dart';
import '../widgets/agro_boton.dart';
import '../widgets/agro_dialogo.dart';
import '../widgets/agro_etapas.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/aviso_error.dart';
import '../widgets/etiqueta_etapa.dart';
import '../widgets/toast_agro.dart';
import '../novedades_service.dart';
import 'detalle_lote_viewmodel.dart';

// Detalle de un lote: etapas, datos, línea de tiempo y botón para cancelar.
class DetalleLoteView extends StatelessWidget {
  final Lote lote;
  const DetalleLoteView({super.key, required this.lote});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => DetalleLoteViewModel(
        c.read<LotesRepository>(),
        c.read<ConexionService>(),
        c.read<NovedadesService>(),
        lote,
      ),
      child: const _Contenido(),
    );
  }
}

// Contenido del detalle: etapa, datos, línea de tiempo y botón de cancelar.
class _Contenido extends StatelessWidget {
  const _Contenido();

  // Pide confirmación antes de cancelar y avisa el resultado.
  Future<void> _cancelar(BuildContext context, DetalleLoteViewModel vm) async {
    final confirmado = await confirmarAgro(
      context,
      titulo: 'Cancelar anuncio',
      mensaje: '¿Seguro que quiere cancelar este anuncio? No se puede deshacer.',
      textoSi: 'Sí, cancelar',
      textoNo: 'No, volver',
      destructivo: true,
      icono: Icons.cancel_outlined,
    );
    if (!confirmado) return;
    final ok = await vm.cancelar();
    if (!context.mounted) return;
    mostrarToastAgro(
      context,
      ok ? 'Anuncio cancelado.' : vm.errorAccion,
      tipo: ok ? TipoToast.exito : TipoToast.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetalleLoteViewModel>();
    final lote = vm.lote;
    final c = context.agro;

    return Scaffold(
      appBar: AgroAppBar(
        titulo: lote.codigo,
        subtitulo: lote.productoNombre,
        atras: true,
      ),
      body: Column(
        children: [
          if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => vm.cargar(silencioso: true),
              child: ListView(
                padding: const EdgeInsets.all(Espacio.l),
                children: [
                  Row(
                    children: [
                      Text('Etapa actual', style: TextStyle(fontSize: 13, color: c.suave)),
                      const Spacer(),
                      EtiquetaEtapa(etapa: lote.estado),
                    ],
                  ),
                  const SizedBox(height: Espacio.s),
                  EntradaAgro(child: BarraEtapas(estado: lote.estado)),
                  if (vm.error.isNotEmpty) ...[
                    const SizedBox(height: Espacio.s),
                    AvisoError(vm.error),
                  ],
                  const SizedBox(height: Espacio.m),
                  EntradaAgro(
                    demora: const Duration(milliseconds: 80),
                    child: _Datos(lote: lote),
                  ),
                  const SizedBox(height: Espacio.l),
                  Text('Línea de tiempo', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: Espacio.s),
                  EntradaAgro(
                    demora: const Duration(milliseconds: 140),
                    child: _LineaDeTiempo(eventos: vm.eventos, sinConexion: vm.desactualizado),
                  ),
                  if (lote.puedeCancelar) ...[
                    const SizedBox(height: Espacio.xl),
                    AgroBoton(
                      texto: vm.cancelando ? 'Cancelando…' : 'Cancelar anuncio',
                      icono: Icons.cancel_outlined,
                      tipo: TipoBoton.destructivo,
                      onPressed: vm.puedeCancelar ? () => _cancelar(context, vm) : null,
                    ),
                    if (vm.sinConexion)
                      Padding(
                        padding: const EdgeInsets.only(top: Espacio.s),
                        child: Text(
                          'Sin conexión: no se puede cancelar ahora.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: c.suave),
                        ),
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
    final c = context.agro;
    final factor = ((factorCalidad[lote.calidad] ?? 0) * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          children: [
            // El valor del lote se destaca cuando ya fue aceptado.
            if (lote.estaAceptado)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: Espacio.m),
                padding: const EdgeInsets.all(Espacio.m),
                decoration: BoxDecoration(
                  color: c.panel,
                  borderRadius: BorderRadius.circular(Radios.medio),
                ),
                child: Row(
                  children: [
                    Icon(Icons.payments_rounded, color: c.verde),
                    const SizedBox(width: Espacio.m),
                    Expanded(child: Text('Valor del lote', style: TextStyle(color: c.suave))),
                    ContadorAgro(
                      valor: lote.valor,
                      formato: fmtDinero,
                      estilo: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.verde),
                    ),
                  ],
                ),
              ),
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
            ],
            if (lote.estaRechazado) _Fila('Motivo del rechazo', lote.motivoRechazo),
          ],
        ),
      ),
    );
  }
}

// Una fila de dos columnas con un dato del lote.
class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;
  const _Fila(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(etiqueta, style: TextStyle(fontSize: 13, color: c.suave))),
          Expanded(child: Text(valor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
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
    final c = context.agro;
    if (eventos.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Text(
            sinConexion
                ? 'La línea de tiempo no está disponible sin conexión.'
                : 'Todavía no hay movimientos.',
            style: TextStyle(color: c.suave),
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.l, Espacio.l, Espacio.s),
        child: Column(
          children: [
            // Cada paso aparece uno tras otro.
            for (var i = 0; i < eventos.length; i++)
              EntradaAgro(
                key: ValueKey(eventos[i].id),
                demora: Duration(milliseconds: 110 * i),
                child: _Paso(evento: eventos[i], ultimo: i == eventos.length - 1),
              ),
          ],
        ),
      ),
    );
  }
}

// Un paso de la línea de tiempo: punto de color, nombre de la etapa y fecha.
class _Paso extends StatelessWidget {
  final Evento evento;
  final bool ultimo;
  const _Paso({required this.evento, required this.ultimo});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final color = colorDeEtapa(evento.estadoNuevo, context.oscuro);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.tarjeta, width: 3),
                    boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 4)],
                  ),
                ),
                if (!ultimo) Expanded(child: Container(width: 2, color: c.panel)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Espacio.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiquetaEtapa[evento.estadoNuevo] ?? evento.estadoNuevo,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  Text(fmtFechaHora(evento.creado), style: TextStyle(fontSize: 12.5, color: c.suave)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
