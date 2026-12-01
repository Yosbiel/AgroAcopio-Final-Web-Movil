import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/catalogo_repository.dart';
import 'data/repositories/cuenta_repository.dart';
import 'data/repositories/lotes_repository.dart';
import 'data/repositories/respaldo.dart';
import 'data/repositories/sesion_repository.dart';
import 'data/services/cache_service.dart';
import 'data/services/conexion_service.dart';
import 'data/services/servidor_service.dart';
import 'ui/app.dart';
import 'ui/novedades_service.dart';
import 'ui/sesion_viewmodel.dart';
import 'ui/widgets/toast_agro.dart';

// Punto de entrada: crea los servicios, los comparte con toda la app y arranca la interfaz.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Servicios: se crean una sola vez y se comparten con toda la app.
  final cache = await CacheService.crear();
  final servidor = ServidorService();
  final conexion = ConexionService(servidor);
  final respaldo = Respaldo(cache, conexion);

  // Avisos de lo que cambia en el centro mientras la app está abierta.
  final novedades = NovedadesService(servidor, conexion)
    ..alNovedad = (n) => mostrarToastGlobal(n.texto, tipo: n.tipo, icono: n.icono);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ConexionService>.value(value: conexion),
        ChangeNotifierProvider<NovedadesService>.value(value: novedades),
        Provider<SesionRepository>.value(value: SesionRepository(servidor, cache)),
        Provider<LotesRepository>.value(value: LotesRepository(servidor, respaldo)),
        Provider<CuentaRepository>.value(value: CuentaRepository(servidor, respaldo)),
        Provider<CatalogoRepository>.value(value: CatalogoRepository(servidor, respaldo)),
        ChangeNotifierProvider<SesionViewModel>(
          create: (c) => SesionViewModel(c.read<SesionRepository>(), conexion, novedades)..iniciar(),
        ),
      ],
      child: const AgroAcopioApp(),
    ),
  );
}
