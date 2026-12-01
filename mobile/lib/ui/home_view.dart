import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/services/conexion_service.dart';
import 'acerca_de.dart';
import 'app.dart';
import 'cuenta/cuenta_view.dart';
import 'lotes/lista_lotes_view.dart';
import 'novedades_service.dart';
import 'precios/precios_view.dart';
import 'sesion_viewmodel.dart';
import 'tema/tokens.dart';
import 'widgets/agro_app_bar.dart';
import 'widgets/agro_dialogo.dart';
import 'widgets/agro_navegacion.dart';
import 'widgets/boton_cuadrado.dart';
import 'widgets/punto_en_vivo.dart';

// Pantalla principal: cabecera arriba, tres pestañas abajo.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

// Estado de la pantalla principal: pestaña activa, transición y menú de la cabecera.
class _HomeViewState extends State<HomeView> with SingleTickerProviderStateMixin {
  int _pestana = 0;
  int _direccion = 1; // 1 = se pasó a una pestaña de la derecha, -1 = de la izquierda

  // Al cambiar de pestaña el contenido entra deslizándose desde el lado correspondiente.
  // Las pantallas se conservan (no se vuelven a cargar).
  late final AnimationController _transicion =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 380), value: 1);
  late final Animation<double> _curva = CurvedAnimation(parent: _transicion, curve: Curves.easeOutCubic);

  static const _titulos = ['Mis lotes', 'Mi cuenta', 'Precios'];
  static const _destinos = [
    DestinoNav(
      icono: Icons.inventory_2_outlined,
      iconoActivo: Icons.inventory_2_rounded,
      texto: 'Mis lotes',
    ),
    DestinoNav(
      icono: Icons.account_balance_wallet_outlined,
      iconoActivo: Icons.account_balance_wallet_rounded,
      texto: 'Mi cuenta',
    ),
    DestinoNav(
      icono: Icons.sell_outlined,
      iconoActivo: Icons.sell_rounded,
      texto: 'Precios',
    ),
  ];

  @override
  void dispose() {
    _transicion.dispose();
    super.dispose();
  }

  void _cambiarPestana(int i) {
    if (i == _pestana) return;
    _direccion = i > _pestana ? 1 : -1;
    setState(() => _pestana = i);
    context.read<NovedadesService>().verPestana(i);
    if (!context.sinAnimaciones) _transicion.forward(from: 0);
  }

  // Menú del botón "···": Acerca de y Cerrar sesión.
  Future<void> _abrirMenu() async {
    final enLinea = context.read<ConexionService>().enLinea;
    final sesion = context.read<SesionViewModel>();
    final url = sesion.sesion?.url ?? '';

    final accion = await showModalBottomSheet<String>(
      context: context,
      builder: (c) {
        final colores = c.agro;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Espacio.m, 0, Espacio.m, Espacio.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
                  leading: Icon(Icons.info_outline_rounded, color: colores.verde),
                  title: const Text('Acerca de', style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => Navigator.pop(c, 'acerca'),
                ),
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
                  leading: Icon(Icons.logout_rounded, color: colores.malo),
                  title: Text('Cerrar sesión',
                      style: TextStyle(fontWeight: FontWeight.w600, color: colores.malo)),
                  onTap: () => Navigator.pop(c, 'salir'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted) return;

    if (accion == 'acerca') {
      await mostrarAcercaDe(context, enLinea: enLinea, url: url);
    } else if (accion == 'salir') {
      final confirmado = await confirmarAgro(
        context,
        titulo: 'Cerrar sesión',
        mensaje: 'Se borrarán los datos guardados en este teléfono. ¿Continuar?',
        textoSi: 'Sí, cerrar sesión',
        destructivo: true,
        icono: Icons.logout_rounded,
      );
      if (confirmado) await sesion.salir();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>().sesion;
    if (sesion == null) return const SizedBox.shrink();
    final enLinea = context.watch<ConexionService>().enLinea;
    final tema = context.watch<TemaApp>();
    final novedades = context.watch<NovedadesService>();

    return Scaffold(
      appBar: AgroAppBar(
        titulo: _titulos[_pestana],
        subtitulo: '${sesion.nombre} · ${sesion.codigo}',
        acciones: [
          PuntoEnVivo(enLinea: enLinea),
          const SizedBox(width: 4),
          BotonCuadrado(
            icono: tema.oscuro ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            tooltip: tema.oscuro ? 'Tema claro' : 'Tema oscuro',
            onTap: tema.alternar,
          ),
          BotonCuadrado(
            icono: Icons.more_horiz_rounded,
            tooltip: 'Menú',
            onTap: _abrirMenu,
          ),
        ],
      ),
      body: ClipRect(
        child: AnimatedBuilder(
          animation: _curva,
          builder: (context, hijo) => Opacity(
            opacity: _curva.value.clamp(0.0, 1.0).toDouble(),
            child: Transform.translate(
              offset: Offset(_direccion * 48 * (1 - _curva.value), 0),
              child: hijo,
            ),
          ),
          child: IndexedStack(
            index: _pestana,
            children: const [ListaLotesView(), CuentaView(), PreciosView()],
          ),
        ),
      ),
      bottomNavigationBar: AgroNavegacion(
        indice: _pestana,
        destinos: _destinos,
        alElegir: _cambiarPestana,
        insignias: [
          for (var i = 0; i < _destinos.length; i++) novedades.tienePendiente(i),
        ],
      ),
    );
  }
}
