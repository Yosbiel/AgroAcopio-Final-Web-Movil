import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formato.dart';
import '../../data/models/cuenta.dart';
import '../../data/models/pago.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../data/services/conexion_service.dart';
import '../sesion_viewmodel.dart';
import '../tema/tokens.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_cache.dart';
import '../widgets/estado_vacio.dart';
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

// Contenido de "Mi cuenta": saldo, totales y lista de pagos, con estados de carga y error.
class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuentaViewModel>();
    final cuenta = vm.cuenta;

    if (vm.cargando && cuenta == null) return const CargaAgro();
    if (cuenta == null) {
      return EstadoVacio(
        icono: Icons.cloud_off_rounded,
        titulo: 'No se pudo cargar la cuenta',
        mensaje: vm.error.isEmpty ? null : vm.error,
        textoAccion: 'Reintentar',
        onAccion: vm.cargar,
      );
    }

    return Column(
      children: [
        if (vm.desactualizado) AvisoCache(fecha: vm.fechaCache),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => vm.cargar(silencioso: true),
            child: ListView(
              padding: const EdgeInsets.all(Espacio.l),
              children: [
                EntradaAgro(child: _TarjetaSaldo(cuenta: cuenta)),
                const SizedBox(height: Espacio.s),
                EntradaAgro(
                  demora: const Duration(milliseconds: 80),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Cifra(
                          titulo: 'Total acreditado',
                          valor: cuenta.acreditado,
                          icono: Icons.trending_up_rounded,
                        ),
                      ),
                      const SizedBox(width: Espacio.m),
                      Expanded(
                        child: _Cifra(
                          titulo: 'Total pagado',
                          valor: cuenta.pagado,
                          icono: Icons.payments_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Espacio.l),
                Text('Pagos recibidos', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: Espacio.s),
                if (vm.pagos.isEmpty)
                  const EstadoVacio(
                    icono: Icons.receipt_long_rounded,
                    titulo: 'Todavía no hay pagos',
                    mensaje: 'Cuando el centro le pague, el pago aparecerá aquí.',
                  )
                else
                  for (var i = 0; i < vm.pagos.length; i++)
                    EntradaAgro(
                      key: ValueKey(vm.pagos[i].id),
                      demora: Duration(milliseconds: 40 * math.min(i, 6)),
                      child: _FilaPago(pago: vm.pagos[i]),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Tarjeta grande con el saldo pendiente.
class _TarjetaSaldo extends StatelessWidget {
  final Cuenta cuenta;
  const _TarjetaSaldo({required this.cuenta});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final debe = cuenta.saldo > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Espacio.xl),
      decoration: BoxDecoration(
        gradient: c.cabecera,
        borderRadius: BorderRadius.circular(Radios.extra),
        boxShadow: [
          BoxShadow(color: c.verde.withAlpha(55), blurRadius: 22, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, size: 18, color: Colors.white.withAlpha(210)),
              const SizedBox(width: Espacio.s),
              Text('Saldo pendiente',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white.withAlpha(210))),
            ],
          ),
          const SizedBox(height: Espacio.s),
          ContadorAgro(
            valor: cuenta.saldo,
            formato: fmtDinero,
            estilo: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(debe ? Icons.schedule_rounded : Icons.check_circle_rounded,
                  size: 16, color: Colors.white.withAlpha(210)),
              const SizedBox(width: 6),
              Text(debe ? 'Lo que el centro le debe' : 'Está al día',
                  style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(210))),
            ],
          ),
        ],
      ),
    );
  }
}

// Tarjeta pequeña con un total (acreditado o pagado) y su contador animado.
class _Cifra extends StatelessWidget {
  final String titulo;
  final double valor;
  final IconData icono;
  const _Cifra({required this.titulo, required this.valor, required this.icono});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.m + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.verde.withAlpha(30),
                borderRadius: BorderRadius.circular(Radios.chico),
              ),
              child: Icon(icono, size: 20, color: c.verde),
            ),
            const SizedBox(height: Espacio.s),
            Text(titulo, style: TextStyle(fontSize: 12.5, color: c.suave)),
            const SizedBox(height: 2),
            ContadorAgro(
              valor: valor,
              formato: fmtDinero,
              estilo: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

// Una fila de la lista de pagos recibidos, con su monto y su fecha.
class _FilaPago extends StatelessWidget {
  final Pago pago;
  const _FilaPago({required this.pago});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.m + 2),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.verde.withAlpha(30),
                borderRadius: BorderRadius.circular(Radios.medio),
              ),
              child: Icon(Icons.south_west_rounded, color: c.verde),
            ),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmtDinero(pago.monto),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text(fmtFechaHora(pago.creado), style: TextStyle(fontSize: 12.5, color: c.suave)),
                ],
              ),
            ),
            Text('Pago', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.verde)),
          ],
        ),
      ),
    );
  }
}
