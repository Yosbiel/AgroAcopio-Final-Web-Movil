import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_view.dart';
import 'login/login_view.dart';
import 'sesion_viewmodel.dart';

// Raíz de la app: tema verde y decisión entre login y pantalla principal.
class AgroAcopioApp extends StatelessWidget {
  const AgroAcopioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroAcopio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF15803D)),
      ),
      home: const _Raiz(),
    );
  }
}

class _Raiz extends StatelessWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    if (sesion.cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (sesion.sesion == null) return const LoginView();
    return const HomeView();
  }
}
