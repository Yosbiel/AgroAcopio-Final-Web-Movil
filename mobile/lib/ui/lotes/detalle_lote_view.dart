import 'package:flutter/material.dart';
import '../../data/models/lote.dart';

// Pantalla provisional: el detalle completo llega en la siguiente entrega.
class DetalleLoteView extends StatelessWidget {
  final Lote lote;
  const DetalleLoteView({super.key, required this.lote});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lote.codigo)),
      body: const Center(child: Text('El detalle del lote llega en la siguiente entrega.')),
    );
  }
}
