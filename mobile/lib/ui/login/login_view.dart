import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/sesion_repository.dart';
import '../sesion_viewmodel.dart';
import '../tema/tokens.dart';
import '../widgets/agro_boton.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_error.dart';
import '../widgets/campo_agro.dart';
import 'login_viewmodel.dart';

// Pantalla de entrada: el productor escribe su código una sola vez.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LoginViewModel(c.read<SesionRepository>(), c.read<SesionViewModel>()),
      child: const _Formulario(),
    );
  }
}

// Pantalla de entrada: crea el ViewModel y muestra el formulario.
class _Formulario extends StatefulWidget {
  const _Formulario();

  @override
  State<_Formulario> createState() => _FormularioState();
}

// Pantalla de entrada: crea el ViewModel y muestra el formulario.
class _FormularioState extends State<_Formulario> {
  final _codigo = TextEditingController();
  final _url = TextEditingController();

  // La dirección del servidor se esconde cuando ya se configuró; así el productor no la ve.
  bool _servidorAbierto = true;

  @override
  void initState() {
    super.initState();
    _url.text = context.read<LoginViewModel>().urlGuardada;
    _servidorAbierto = _url.text.isEmpty;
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
    final c = context.agro;

    // Si el servidor falla o falta la dirección, se muestra la configuración.
    final mostrarServidor = _servidorAbierto || vm.errorUrl != null || vm.error.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Espacio.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EntradaAgro(
                    child: Container(
                      padding: const EdgeInsets.all(Espacio.xl),
                      decoration: BoxDecoration(
                        gradient: c.cabecera,
                        borderRadius: BorderRadius.circular(Radios.hoja),
                        boxShadow: [
                          BoxShadow(
                            color: c.verde.withAlpha(60),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: context.sinAnimaciones ? Duration.zero : const Duration(milliseconds: 1000),
                            curve: Curves.elasticOut,
                            builder: (context, escala, hijo) => Transform.scale(scale: escala, child: hijo),
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.eco_rounded, size: 34, color: Color(0xFF15803D)),
                            ),
                          ),
                          const SizedBox(height: Espacio.m),
                          const Text('AgroAcopio',
                              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                          const SizedBox(height: 2),
                          Text('Centro de acopio · productores',
                              style: TextStyle(fontSize: 13.5, color: Colors.white.withAlpha(210))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Espacio.xxl),
                  EntradaAgro(
                    demora: const Duration(milliseconds: 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Bienvenido', style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text('Entre con su código de productor',
                            style: TextStyle(fontSize: 14, color: c.suave)),
                        const SizedBox(height: Espacio.xl),
                        CampoAgro(
                          etiqueta: 'Código de productor',
                          controller: _codigo,
                          hint: 'PR-XXXXXX',
                          mayusculas: TextCapitalization.characters,
                          maxLength: 20,
                          error: vm.errorCodigo,
                          onChanged: (_) => vm.limpiarErrorCodigo(),
                        ),
                        const SizedBox(height: Espacio.m),
                        InkWell(
                          borderRadius: BorderRadius.circular(Radios.chico),
                          onTap: () => setState(() => _servidorAbierto = !_servidorAbierto),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: Espacio.s),
                            child: Row(
                              children: [
                                Icon(Icons.dns_rounded, size: 18, color: c.suave),
                                const SizedBox(width: Espacio.s),
                                Expanded(
                                  child: Text('Configuración del servidor',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.suave)),
                                ),
                                Icon(
                                  mostrarServidor ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                                  color: c.suave,
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: Mov.normal,
                          curve: Mov.curva,
                          alignment: Alignment.topCenter,
                          child: mostrarServidor
                              ? Padding(
                                  padding: const EdgeInsets.only(top: Espacio.xs, bottom: Espacio.s),
                                  child: CampoAgro(
                                    etiqueta: 'Dirección del servidor',
                                    controller: _url,
                                    hint: 'http://192.168.1.20:8090',
                                    teclado: TextInputType.url,
                                    error: vm.errorUrl,
                                    ayuda: 'Solo hay que escribirla la primera vez.',
                                    onChanged: (_) => vm.limpiarErrorUrl(),
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        if (vm.error.isNotEmpty) ...[
                          const SizedBox(height: Espacio.s),
                          AvisoError(vm.error),
                        ],
                        const SizedBox(height: Espacio.xl),
                        AgroBoton(
                          texto: 'Entrar',
                          icono: Icons.login_rounded,
                          brillo: true,
                          cargando: vm.ocupado,
                          onPressed: () => vm.entrar(_codigo.text, _url.text),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
