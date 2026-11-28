import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_view.dart';
import 'login/login_view.dart';
import 'sesion_viewmodel.dart';

// Controla y guarda el tema visual de la aplicación.
class TemaApp extends ChangeNotifier {
  TemaApp() { _cargar(); }
  bool oscuro = false;
  Future<void> _cargar() async {
    final p = await SharedPreferences.getInstance();
    oscuro = p.getBool('tema_oscuro') ?? false;
    notifyListeners();
  }
  Future<void> alternar() async {
    oscuro = !oscuro;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('tema_oscuro', oscuro);
  }
}

class AgroAcopioApp extends StatelessWidget {
  const AgroAcopioApp({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => TemaApp(),
    child: const _Aplicacion(),
  );
}

class _Aplicacion extends StatelessWidget {
  const _Aplicacion();
  @override
  Widget build(BuildContext context) {
    final tema = context.watch<TemaApp>();
    const verde = Color(0xFF15803D);
    const naranja = Color(0xFFF0900F);
    final claro = ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: verde, brightness: Brightness.light), scaffoldBackgroundColor: const Color(0xFFF1F6F2));
    final oscuro = ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4ADE80), brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF0B1810));
    ThemeData preparar(ThemeData base, bool dark) {
      final cs = base.colorScheme;
      return base.copyWith(
        appBarTheme: AppBarTheme(backgroundColor: dark ? const Color(0xFF0F3A22) : const Color(0xFF0F3D22), foregroundColor: Colors.white, elevation: 0, centerTitle: false, titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 19)),
        cardTheme: CardThemeData(color: dark ? const Color(0xFF132519) : Colors.white, elevation: dark ? 0 : 2, shadowColor: const Color(0x2215803D), margin: const EdgeInsets.symmetric(vertical: 7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: dark ? Colors.white.withOpacity(.07) : verde.withOpacity(.10))), clipBehavior: Clip.antiAlias),
        inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: dark ? const Color(0xFF1D3A29) : const Color(0xFFE8F2EB), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.primary, width: 1.5)), contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15)),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: naranja, foregroundColor: Colors.white, elevation: 1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13), textStyle: const TextStyle(fontWeight: FontWeight.w700))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12))),
        navigationBarTheme: NavigationBarThemeData(backgroundColor: dark ? const Color(0xFF132519) : Colors.white, indicatorColor: dark ? const Color(0xFF1D3A29) : const Color(0xFFDCEFE2), elevation: 8, labelTextStyle: const MaterialStatePropertyAll(TextStyle(fontWeight: FontWeight.w600))),
        floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: naranja, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        chipTheme: base.chipTheme.copyWith(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), side: BorderSide.none),
        snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      );
    }
    return MaterialApp(title: 'AgroAcopio', debugShowCheckedModeBanner: false, theme: preparar(claro, false), darkTheme: preparar(oscuro, true), themeMode: tema.oscuro ? ThemeMode.dark : ThemeMode.light, home: const _Raiz());
  }
}

class _Raiz extends StatelessWidget {
  const _Raiz();
  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    if (sesion.cargando) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (sesion.sesion == null) return const LoginView();
    return const HomeView();
  }
}
