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
import 'anunciar_viewmodel.dart';
import '../widgets/animaciones_agro.dart';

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

class _Formulario extends StatefulWidget {
  const _Formulario();

  @override
  State<_Formulario> createState() => _FormularioState();
}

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
          source: ImageSource.camera, imageQuality: 80, maxWidth: 1600);
      if (foto != null) vm.agregarFotos([foto.path]);
    } catch (_) {
      vm.mostrarError('No se pudo abrir la cámara.');
    }
  }

  // Envía el anuncio y, si sale bien, muestra el código que asignó el servidor.
  Future<void> _enviar(AnunciarViewModel vm) async {
    final lote = await vm.enviar(_cantidad.text);
    if (lote == null || !mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        title: const Text('Entrega anunciada'),
        content: Text('El código de su lote es:\n\n${lote.codigo}'),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Entendido')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnunciarViewModel>();
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Anunciar entrega')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          if (!context.watch<ConexionService>().enLinea)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.red.shade100,
              child: const Text('Sin conexión: no se puede anunciar una entrega ahora.'),
            ),
          if (vm.cargandoProductos)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
          else if (vm.errorCarga.isNotEmpty) ...[
            Text(vm.errorCarga, style: TextStyle(color: colores.error)),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: vm.cargarProductos, child: const Text('Reintentar')),
          ] else
            DropdownButtonFormField<String>(
              value: vm.productoId,
              decoration: const InputDecoration(labelText: 'Producto', border: OutlineInputBorder()),
              items: [
                for (final p in vm.productos) DropdownMenuItem(value: p.id, child: Text(p.nombre)),
              ],
              onChanged: vm.elegirProducto,
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _cantidad,
            maxLength: 12,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Cantidad estimada (kg)',
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _elegirFecha(vm),
            icon: const Icon(Icons.event),
            label: Text('Fecha prevista de llegada: ${fmtDia(fechaParaServidor(vm.fecha))}'),
          ),
          const SizedBox(height: 20),
          Text('Fotos del lote (opcional) · ${vm.fotos.length} de ${Config.maxFotos}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < vm.fotos.length; i++)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(vm.fotos[i]), width: 90, height: 90, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () => vm.quitarFoto(i),
                        child: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: vm.puedeAgregarFotos ? () => _desdeGaleria(vm) : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galería'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: vm.puedeAgregarFotos ? () => _desdeCamara(vm) : null,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Cámara'),
              ),
            ],
          ),
          if (vm.error.isNotEmpty) ...[const SizedBox(height: 12), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: colores.errorContainer, borderRadius: BorderRadius.circular(14)), child: Row(children: [Icon(Icons.error_outline, color: colores.error), const SizedBox(width: 8), Expanded(child: Text(vm.error, style: TextStyle(color: colores.error)))])),],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: vm.puedeEnviar ? () => _enviar(vm) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(vm.enviando ? 'Enviando…' : 'Anunciar entrega'),
            ),
          ),
        ],
      ),
    );
  }
}
