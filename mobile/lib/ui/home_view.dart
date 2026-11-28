import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/services/conexion_service.dart';
import 'cuenta/cuenta_view.dart';
import 'lotes/lista_lotes_view.dart';
import 'precios/precios_view.dart';
import 'sesion_viewmodel.dart';
import 'app.dart';

// Pantalla principal: tres pestañas abajo y un menú arriba.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _pestana = 0;
  static const _titulos = ['Mis lotes', 'Mi cuenta', 'Precios'];

  Future<void> _cerrarSesion() async {
    final vm = context.read<SesionViewModel>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Se borrarán los datos guardados en este teléfono. ¿Continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sí')),
        ],
      ),
    );
    if (confirmado == true) await vm.salir();
  }

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>().sesion!;
    final enLinea = context.watch<ConexionService>().enLinea;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0F3D22), Color(0xFF166534), Color(0xFF22A05A)], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        title: Text(_titulos[_pestana]),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'salir') _cerrarSesion();
              if (v == 'tema') context.read<TemaApp>().alternar();
            },
            itemBuilder: (_) => [
              PopupMenuItem(enabled: false, child: Text('${sesion.nombre} (${sesion.codigo})')),
              PopupMenuItem(value: 'tema', child: Row(children: [Icon(context.watch<TemaApp>().oscuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined), const SizedBox(width: 10), Text(context.watch<TemaApp>().oscuro ? 'Modo claro' : 'Modo oscuro')])),
              const PopupMenuItem(value: 'salir', child: Text('Cerrar sesión')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (!enLinea)
            Container(
              width: double.infinity,
              color: Colors.red.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: const Text('Sin conexión con el servidor', style: TextStyle(fontSize: 12.5)),
            ),
          Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 280), transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: SlideTransition(position: Tween(begin: const Offset(0, .025), end: Offset.zero).animate(animation), child: child)), child: KeyedSubtree(key: ValueKey(_pestana), child: [const ListaLotesView(), const CuentaView(), const PreciosView()][_pestana]))),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Mis lotes'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Mi cuenta'),
          NavigationDestination(icon: Icon(Icons.sell_outlined), label: 'Precios'),
        ],
      ),
    );
  }
}
