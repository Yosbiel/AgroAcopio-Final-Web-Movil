import 'package:flutter/material.dart';

// Pantalla provisional: anunciar entregas llega en la siguiente entrega.
class AnunciarView extends StatelessWidget {
  const AnunciarView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anunciar entrega')),
      body: const Center(child: Text('Esta pantalla llega en la siguiente entrega.')),
    );
  }
}
