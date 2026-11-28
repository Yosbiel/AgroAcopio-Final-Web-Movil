import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models/producto.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/services/conexion_service.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/animaciones_agro.dart';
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

class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PreciosViewModel>();

    if (vm.cargando && vm.productos.isEmpty) {
      return const CargaAgro();
    }
    if (vm.productos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.error.isEmpty ? 'No hay productos en el catálogo.' : vm.error,
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: vm.cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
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
              padding: const EdgeInsets.all(16),
              children: [
                const _FactoresCalidad(),
                if (mejor != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Ahora mismo el producto mejor pagado es ${mejor.nombre} '
                    '(${fmtDinero(mejor.precioKg)} por kg en calidad A).',
                  ),
                ],
                const SizedBox(height: 16),
                Text('Precio vigente por producto',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (var i = 0; i < vm.productos.length; i++) EntradaAgro(demora: Duration(milliseconds: i < 5 ? i * 40 : 0), child: _TarjetaProducto(producto: vm.productos[i])),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Cuánto del precio se paga según la calidad.
class _FactoresCalidad extends StatelessWidget {
  const _FactoresCalidad();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cuánto paga cada calidad', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final c in factorCalidad.keys)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('Calidad $c: paga el ${(factorCalidad[c]! * 100).round()} % del precio'),
              ),
          ],
        ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(producto.nombre, style: Theme.of(context).textTheme.titleMedium),
                ),
                Text('${fmtDinero(producto.precioKg)} por kg',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Text('Vida útil: ${producto.vidaUtilDias} días',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final c in factorCalidad.keys)
                  Expanded(
                    child: Column(
                      children: [
                        Text('Calidad $c', style: const TextStyle(fontSize: 12)),
                        Text(fmtDinero(producto.precioKg * factorCalidad[c]!),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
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
