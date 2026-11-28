import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/sesion_repository.dart';
import '../sesion_viewmodel.dart';
import 'login_viewmodel.dart';
import '../widgets/animaciones_agro.dart';

// Pantalla de entrada: el productor escribe su código una sola vez.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LoginViewModel(c.read<SesionRepository>(), c.read<SesionViewModel>()),
      child: const _FormularioLogin(),
    );
  }
}

class _FormularioLogin extends StatefulWidget {
  const _FormularioLogin();

  @override
  State<_FormularioLogin> createState() => _FormularioLoginState();
}

class _FormularioLoginState extends State<_FormularioLogin> {
  final _codigo = TextEditingController();
  final _url = TextEditingController();

  @override
  void initState() {
    super.initState();
    _url.text = context.read<LoginViewModel>().urlGuardada;
  }

  @override
  void dispose() {
    _codigo.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: EntradaAgro(child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EntradaAgro(child: Container(height: 150, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0F3D22), Color(0xFF166534), Color(0xFF22A05A)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: const Color(0xFF15803D).withOpacity(.22), blurRadius: 22, offset: const Offset(0, 8))]), child: Stack(children: [const Center(child: Icon(Icons.eco_rounded, size: 76, color: Colors.white)), Positioned.fill(child: IgnorePointer(child: ClipRRect(borderRadius: BorderRadius.circular(28), child: BrilloAgro(child: Container(color: Colors.white.withOpacity(.025))))))]))),
                  const SizedBox(height: 18),
                  Text('AgroAcopio',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  const Text('Entre con su código de productor',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _codigo,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Código de productor',
                      hintText: 'PR-XXXXXX',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Dirección del servidor',
                      hintText: 'http://192.168.1.20:8090',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (vm.error.isNotEmpty) ...[const SizedBox(height: 12), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: colores.errorContainer, borderRadius: BorderRadius.circular(14)), child: Row(children: [Icon(Icons.error_outline, color: colores.error), const SizedBox(width: 8), Expanded(child: Text(vm.error, style: TextStyle(color: colores.error)))])),],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: vm.ocupado ? null : () => vm.entrar(_codigo.text, _url.text),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(vm.ocupado ? 'Comprobando…' : 'Entrar'),
                    ),
                  ),
                ],
              )),
            ),
          ),
        ),
      ),
    );
  }
}
