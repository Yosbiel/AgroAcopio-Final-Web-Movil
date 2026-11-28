import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formato.dart';
import '../../data/models/cuenta.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../data/services/conexion_service.dart';
import '../sesion_viewmodel.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/animaciones_agro.dart';
import 'cuenta_viewmodel.dart';

// Pestaña "Mi cuenta": cuánto se le acredita, cuánto se le pagó y cuánto se le debe.
class CuentaView extends StatelessWidget {
  const CuentaView({super.key});

  @override
  Widget build(BuildContext context) {
    final productorId = context.read<SesionViewModel>().sesion!.productorId;
    return ChangeNotifierProvider(
      create: (c) => CuentaViewModel(
        c.read<CuentaRepository>(),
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
    final vm = context.watch<CuentaViewModel>();
    final cuenta = vm.cuenta;

    if (vm.cargando && cuenta == null) {
      return const CargaAgro();
    }
    if (cuenta == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.error.isEmpty ? 'No se pudo cargar la cuenta.' : vm.error,
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: vm.cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => vm.cargar(silencioso: true),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Datos del productor: así su código se ve también sin conexión.
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(cuenta.nombre),
                    subtitle: Text('Código de productor: ${cuenta.codigo}'),
                  ),
                ),
                _Totales(cuenta: cuenta),
                const SizedBox(height: 20),
                Text('Pagos recibidos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (vm.pagos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Todavía no ha recibido pagos.'),
                  )
                else
                  for (var i = 0; i < vm.pagos.length; i++)
                    EntradaAgro(demora: Duration(milliseconds: i < 5 ? i * 40 : 0), child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: Text(fmtDinero(vm.pagos[i].monto)),
                        subtitle: Text(fmtFechaHora(vm.pagos[i].creado)),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Tarjeta grande con el saldo y dos pequeñas con lo acreditado y lo pagado.
class _Totales extends StatelessWidget {
  final Cuenta cuenta;
  const _Totales({required this.cuenta});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Column(
      children: [
        Card(
          color: colores.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text('Saldo pendiente'),
                const SizedBox(height: 4),
                Text(fmtDinero(cuenta.saldo),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: colores.onPrimaryContainer)),
                const SizedBox(height: 2),
                Text(cuenta.saldo > 0 ? 'Lo que el centro le debe' : 'Está al día'),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: _Cifra(titulo: 'Total acreditado', valor: cuenta.acreditado)),
            Expanded(child: _Cifra(titulo: 'Total pagado', valor: cuenta.pagado)),
          ],
        ),
      ],
    );
  }
}

class _Cifra extends StatelessWidget {
  final String titulo;
  final double valor;
  const _Cifra({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 4),
            Text(fmtDinero(valor), style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
