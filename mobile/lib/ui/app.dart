import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_view.dart';
import 'login/login_view.dart';
import 'sesion_viewmodel.dart';
import 'tema/rutas.dart';
import 'tema/tema.dart';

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

// Widget raíz: configura el tema claro y oscuro y el navegador de la app.
class AgroAcopioApp extends StatelessWidget {
  const AgroAcopioApp({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => TemaApp(),
    child: const _Aplicacion(),
  );
}

// Aplica el tema elegido y la barra de estado que corresponde a cada modo.
class _Aplicacion extends StatelessWidget {
  const _Aplicacion();

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<TemaApp>();
    return MaterialApp(
      title: 'AgroAcopio',
      navigatorKey: navegadorKey,
      debugShowCheckedModeBanner: false,
      // Los iconos de la barra de estado del teléfono (hora, batería) siguen al tema.
      builder: (context, child) {
        final oscuro = Theme.of(context).brightness == Brightness.dark;
        final estilo = (oscuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: estilo,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: construirTema(Brightness.light),
      darkTheme: construirTema(Brightness.dark),
      themeMode: tema.oscuro ? ThemeMode.dark : ThemeMode.light,
      home: const _Raiz(),
    );
  }
}

// Decide qué mostrar: un cargador mientras se lee la sesión, el login o la pantalla principal.
class _Raiz extends StatelessWidget {
  const _Raiz();
  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    if (sesion.cargando) return const _BienvenidaAgro();
    if (sesion.sesion == null) return const LoginView();
    return const HomeView();
  }
}

// Splash breve que acompaña la inicialización de la sesión.
class _BienvenidaAgro extends StatefulWidget {
  const _BienvenidaAgro();
  @override State<_BienvenidaAgro> createState() => _BienvenidaAgroState();
}
// Estado de la bienvenida animada que se ve al abrir la app.
class _BienvenidaAgroState extends State<_BienvenidaAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(vsync: this, duration: const Duration(milliseconds: 950))..forward();
  late final Animation<double> _opacidad = CurvedAnimation(parent: _control, curve: Curves.easeOut);
  late final Animation<double> _escala = Tween<double>(begin: .82, end: 1.0).animate(CurvedAnimation(parent: _control, curve: Curves.easeOutBack));

  @override
  void dispose() { _control.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B1810), Color(0xFF0F3D22), Color(0xFF166534)])),
        child: Center(
          child: FadeTransition(
            opacity: _opacidad,
            child: ScaleTransition(
              scale: _escala,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 104, height: 104, decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(32), border: Border.all(color: Colors.white.withOpacity(.18))), child: const Icon(Icons.eco_rounded, size: 66, color: Color(0xFFB9F6CA))),
                const SizedBox(height: 24),
                const Text('AgroAcopio', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: .3)),
                const SizedBox(height: 8),
                const Text('Conectando el campo con oportunidades', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 30),
                SizedBox(width: 110, child: ClipRRect(borderRadius: BorderRadius.circular(10), child: const LinearProgressIndicator(minHeight: 4, backgroundColor: Color(0x334ADE80), valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80))))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
