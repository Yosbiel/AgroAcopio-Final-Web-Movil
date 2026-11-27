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
import 'ui/sesion_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Servicios: se crean una sola vez y se comparten con toda la app.
  final cache = await CacheService.crear();
  final servidor = ServidorService();
  final conexion = ConexionService(servidor);
  final respaldo = Respaldo(cache, conexion);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ConexionService>.value(value: conexion),
        Provider<SesionRepository>.value(value: SesionRepository(servidor, cache)),
        Provider<LotesRepository>.value(value: LotesRepository(servidor, respaldo)),
        Provider<CuentaRepository>.value(value: CuentaRepository(servidor, respaldo)),
        Provider<CatalogoRepository>.value(value: CatalogoRepository(servidor, respaldo)),
        ChangeNotifierProvider<SesionViewModel>(
          create: (c) => SesionViewModel(c.read<SesionRepository>(), conexion)..iniciar(),
        ),
      ],
      child: const AgroAcopioApp(),
    ),
  );
}
