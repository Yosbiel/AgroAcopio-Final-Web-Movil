import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/config.dart';
import '../../core/formato.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../sesion_viewmodel.dart';
import '../tema/tokens.dart';
import '../widgets/agro_app_bar.dart';
import '../widgets/agro_boton.dart';
import '../widgets/agro_dialogo.dart';
import '../widgets/agro_selector.dart';
import '../widgets/animaciones_agro.dart';
import '../widgets/aviso_error.dart';
import '../widgets/campo_agro.dart';
import 'anunciar_viewmodel.dart';

// Pantalla para anunciar una entrega: producto, kilos, fecha y hasta 3 fotos.
class AnunciarView extends StatelessWidget {
  const AnunciarView({super.key});

  @override
  Widget build(BuildContext context) {
    final productorId = context.read<SesionViewModel>().sesion!.productorId;
    return ChangeNotifierProvider(
      create: (c) => AnunciarViewModel(
        c.read<LotesRepository>(),
        c.read<CatalogoRepository>(),
        productorId,
        c.read<ConexionService>(),
      ),
      child: const _Formulario(),
    );
  }
}

// Pantalla de anunciar entrega: crea el ViewModel y muestra el formulario.
class _Formulario extends StatefulWidget {
  const _Formulario();

  @override
  State<_Formulario> createState() => _FormularioState();
}

// Pantalla de anunciar entrega: crea el ViewModel y muestra el formulario.
class _FormularioState extends State<_Formulario> {
  final _cantidad = TextEditingController();
  final _selector = ImagePicker();

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  // Abre el calendario; no deja elegir días anteriores a hoy.
  Future<void> _elegirFecha(AnunciarViewModel vm) async {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final elegida = await showDatePicker(
      context: context,
      initialDate: vm.fecha.isBefore(inicio) ? inicio : vm.fecha,
      firstDate: inicio,
      lastDate: inicio.add(const Duration(days: 365)),
      helpText: 'Fecha prevista de llegada',
    );
    if (elegida != null) vm.elegirFecha(elegida);
  }

  Future<void> _desdeGaleria(AnunciarViewModel vm) async {
    try {
      final archivos = await _selector.pickMultiImage(imageQuality: 80, maxWidth: 1600);
      vm.agregarFotos(archivos.map((x) => x.path).toList());
    } catch (_) {
      vm.mostrarError('No se pudo abrir la galería.');
    }
  }

  Future<void> _desdeCamara(AnunciarViewModel vm) async {
    try {
      final foto = await _selector.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (foto != null) vm.agregarFotos([foto.path]);
    } catch (_) {
      vm.mostrarError('No se pudo abrir la cámara.');
    }
  }

  // Envía el anuncio y, si sale bien, muestra el código que asignó el servidor.
  Future<void> _enviar(AnunciarViewModel vm) async {
    final lote = await vm.enviar(_cantidad.text);
    if (lote == null || !mounted) return;
    await avisoAgro(
      context,
      titulo: 'Entrega anunciada',
      mensaje: 'Guarde el código de su lote para seguirlo en la app:',
      destacado: lote.codigo,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnunciarViewModel>();
    final enLinea = context.watch<ConexionService>().enLinea;
    final c = context.agro;

    return Scaffold(
      appBar: const AgroAppBar(
        titulo: 'Anunciar entrega',
        subtitulo: 'Avise al centro qué va a llevar',
        atras: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Espacio.l),
        children: [
          if (!enLinea) ...[
            Container(
              padding: const EdgeInsets.all(Espacio.m),
              decoration: BoxDecoration(
                color: c.ambar.withAlpha(36),
                borderRadius: BorderRadius.circular(Radios.medio),
                border: Border.all(color: c.ambar.withAlpha(110)),
              ),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 20, color: c.ambarOscuro),
                  const SizedBox(width: Espacio.s),
                  const Expanded(child: Text('Sin conexión: no se puede anunciar una entrega ahora.')),
                ],
              ),
            ),
            const SizedBox(height: Espacio.l),
          ],
          EntradaAgro(child: _Producto(vm: vm)),
          const SizedBox(height: Espacio.l),
          CampoAgro(
            etiqueta: 'Cantidad estimada (kg)',
            controller: _cantidad,
            hint: 'Por ejemplo 120',
            teclado: const TextInputType.numberWithOptions(decimal: true),
            maxLength: 12,
            error: vm.errorCantidad,
            onChanged: (_) => vm.limpiarErrorCantidad(),
          ),
          const SizedBox(height: Espacio.l),
          _CampoFecha(vm: vm, alTocar: () => _elegirFecha(vm)),
          const SizedBox(height: Espacio.xl),
          _Fotos(vm: vm, alGaleria: () => _desdeGaleria(vm), alCamara: () => _desdeCamara(vm)),
          if (vm.error.isNotEmpty) ...[
            const SizedBox(height: Espacio.l),
            AvisoError(vm.error),
          ],
          const SizedBox(height: Espacio.xl),
          AgroBoton(
            texto: 'Anunciar entrega',
            icono: Icons.campaign_rounded,
            brillo: true,
            cargando: vm.enviando,
            onPressed: vm.puedeEnviar ? () => _enviar(vm) : null,
          ),
        ],
      ),
    );
  }
}

// Selector de producto con sus tres estados: cargando, error o lista.
class _Producto extends StatelessWidget {
  final AnunciarViewModel vm;
  const _Producto({required this.vm});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    if (vm.cargandoProductos) {
      return Container(
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.panel, borderRadius: BorderRadius.circular(Radios.medio)),
        child: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.6)),
      );
    }
    if (vm.errorCarga.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AvisoError(vm.errorCarga),
          const SizedBox(height: Espacio.s),
          AgroBoton(
            texto: 'Reintentar',
            tipo: TipoBoton.suave,
            icono: Icons.refresh_rounded,
            onPressed: vm.cargarProductos,
          ),
        ],
      );
    }
    return AgroSelector<String>(
      etiqueta: 'Producto',
      placeholder: 'Elija el producto',
      valor: vm.productoId,
      error: vm.errorProducto,
      opciones: [
        for (final p in vm.productos)
          OpcionAgro<String>(p.id, p.nombre, detalle: '${fmtDinero(p.precioKg)} por kg · dura ${p.vidaUtilDias} días'),
      ],
      onChanged: vm.elegirProducto,
    );
  }
}

// Campo de fecha: se ve como los demás, y al tocarlo abre el calendario.
class _CampoFecha extends StatelessWidget {
  final AnunciarViewModel vm;
  final VoidCallback alTocar;
  const _CampoFecha({required this.vm, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final error = vm.errorFecha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fecha prevista de llegada',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.suave)),
        const SizedBox(height: 6),
        Material(
          color: c.panel,
          borderRadius: BorderRadius.circular(Radios.medio),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radios.medio),
            onTap: alTocar,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radios.medio),
                border: error != null ? Border.all(color: c.malo, width: 1.5) : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(fmtDia(fechaParaServidor(vm.fecha)), style: const TextStyle(fontSize: 15)),
                  ),
                  Icon(Icons.event_rounded, color: c.suave),
                ],
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline_rounded, size: 16, color: c.malo),
                const SizedBox(width: 6),
                Expanded(child: Text(error, style: TextStyle(fontSize: 12.5, color: c.malo))),
              ],
            ),
          ),
      ],
    );
  }
}

// Fotos del lote: miniaturas con su botón para quitarlas y botones para agregar más.
class _Fotos extends StatelessWidget {
  final AnunciarViewModel vm;
  final VoidCallback alGaleria;
  final VoidCallback alCamara;
  const _Fotos({required this.vm, required this.alGaleria, required this.alCamara});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Fotos del lote (opcional)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.suave)),
            const Spacer(),
            Text('${vm.fotos.length} de ${Config.maxFotos}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.verde)),
          ],
        ),
        if (vm.fotos.isNotEmpty) ...[
          const SizedBox(height: Espacio.s),
          Wrap(
            spacing: Espacio.s,
            runSpacing: Espacio.s,
            children: [
              for (var i = 0; i < vm.fotos.length; i++)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Radios.medio),
                      child: Image.file(File(vm.fotos[i]), width: 92, height: 92, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => vm.quitarFoto(i),
                        child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close_rounded, size: 15, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
        const SizedBox(height: Espacio.s),
        Row(
          children: [
            Expanded(
              child: AgroBoton(
                texto: 'Galería',
                icono: Icons.photo_library_outlined,
                tipo: TipoBoton.suave,
                onPressed: vm.puedeAgregarFotos ? alGaleria : null,
              ),
            ),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: AgroBoton(
                texto: 'Cámara',
                icono: Icons.photo_camera_outlined,
                tipo: TipoBoton.suave,
                onPressed: vm.puedeAgregarFotos ? alCamara : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
