import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/producto.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/services/conexion_service.dart';
import '../tema/tokens.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/estado_vacio.dart';
import 'precios_viewmodel.dart';

// Pestaña "Precios": ayuda al productor a decidir qué le conviene entregar.
class PreciosView extends StatelessWidget {
  const PreciosView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => PreciosViewModel(
        c.read<CatalogoRepository>(),
        c.read<ConexionService>(),
      ),
      child: const _Contenido(),
    );
  }
}

// Contenido de "Precios": calidades, consejo y precio de cada producto.
class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PreciosViewModel>();

    if (vm.cargando && vm.productos.isEmpty) return const CargaAgro();
    if (vm.productos.isEmpty) {
      return EstadoVacio(
        icono: vm.error.isEmpty ? Icons.sell_rounded : Icons.cloud_off_rounded,
        titulo: vm.error.isEmpty ? 'No hay productos en el catálogo' : 'No se pudieron cargar los precios',
        mensaje: vm.error.isEmpty ? null : vm.error,
        textoAccion: 'Reintentar',
        onAccion: vm.cargar,
      );
    }

    final mejor = vm.mejorPagado;
    return Column(
      children: [
        if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => vm.cargar(silencioso: true),
            child: ListView(
              padding: const EdgeInsets.all(Espacio.l),
              children: [
                const EntradaAgro(child: _CalidadesCard()),
                if (mejor != null) ...[
                  const SizedBox(height: Espacio.s),
                  EntradaAgro(
                    demora: const Duration(milliseconds: 70),
                    child: _Consejo(producto: mejor),
                  ),
                ],
                const SizedBox(height: Espacio.l),
                Text('Precio vigente por producto', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: Espacio.s),
                for (var i = 0; i < vm.productos.length; i++)
                  EntradaAgro(
                    key: ValueKey(vm.productos[i].id),
                    demora: Duration(milliseconds: 40 * math.min(i, 6)),
                    child: _TarjetaProducto(producto: vm.productos[i]),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Cuánto del precio se paga según la calidad, con barras que se llenan.
class _CalidadesCard extends StatelessWidget {
  const _CalidadesCard();

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final colores = {'A': c.verde, 'B': c.ambar, 'C': c.malo};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cuánto paga cada calidad', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: Espacio.xs),
            Text('El centro paga un porcentaje del precio según la calidad del lote.',
                style: TextStyle(fontSize: 12.5, color: c.suave)),
            const SizedBox(height: Espacio.m),
            for (final calidad in factorCalidad.keys)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      child: Text('Calidad $calidad',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    ),
                    Expanded(
                      child: _Barra(factor: factorCalidad[calidad]!, color: colores[calidad] ?? c.verde),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text('${(factorCalidad[calidad]! * 100).round()} %',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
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

// Barra horizontal que se llena hasta `factor` (de 0 a 1).
class _Barra extends StatelessWidget {
  final double factor;
  final Color color;
  const _Barra({required this.factor, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 12,
        child: Stack(
          children: [
            Container(color: c.panel),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: factor),
              duration: context.sinAnimaciones ? Duration.zero : Mov.lento,
              curve: Mov.curva,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: Container(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Recuadro que indica el producto mejor pagado en calidad A.
class _Consejo extends StatelessWidget {
  final Producto producto;
  const _Consejo({required this.producto});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Container(
      padding: const EdgeInsets.all(Espacio.m + 2),
      decoration: BoxDecoration(
        color: c.ambar.withAlpha(30),
        borderRadius: BorderRadius.circular(Radios.grande),
        border: Border.all(color: c.ambar.withAlpha(100)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_rounded, color: c.ambarOscuro),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Text(
              'Ahora mismo el producto mejor pagado es ${producto.nombre} '
              '(${fmtDinero(producto.precioKg)} por kg en calidad A).',
              style: const TextStyle(fontSize: 13.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// Un producto con su precio y lo que recibiría por kilo en cada calidad.
class _TarjetaProducto extends StatelessWidget {
  final Producto producto;
  const _TarjetaProducto({required this.producto});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(producto.nombre, style: Theme.of(context).textTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.verde.withAlpha(30),
                    borderRadius: BorderRadius.circular(Radios.chico),
                  ),
                  child: Text('${fmtDinero(producto.precioKg)} por kg',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: c.verde)),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text('Dura ${producto.vidaUtilDias} días desde que llega al centro',
                style: TextStyle(fontSize: 12.5, color: c.suave)),
            const SizedBox(height: Espacio.m),
            Row(
              children: [
                for (final calidad in factorCalidad.keys)
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: calidad == 'C' ? 0 : Espacio.s),
                      padding: const EdgeInsets.symmetric(vertical: Espacio.s + 2),
                      decoration: BoxDecoration(
                        color: c.panel,
                        borderRadius: BorderRadius.circular(Radios.chico),
                      ),
                      child: Column(
                        children: [
                          Text('Calidad $calidad', style: TextStyle(fontSize: 12, color: c.suave)),
                          const SizedBox(height: 2),
                          Text(fmtDinero(producto.precioKg * factorCalidad[calidad]!),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
