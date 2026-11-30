import 'package:flutter/material.dart';

// Llave del navegador de la app. Sirve para mostrar avisos desde cualquier lugar,
// aunque no haya una pantalla a mano (por ejemplo, cuando llega un cambio del servidor).
final GlobalKey<NavigatorState> navegadorKey = GlobalKey<NavigatorState>();

// Transición entre pantallas: la nueva entra deslizándose desde la derecha con un desvanecido,
// y la anterior se mueve un poco hacia la izquierda.
Route<T> rutaAgro<T>(Widget pagina) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animacion, secundaria) => pagina,
    transitionsBuilder: (context, animacion, secundaria, hijo) {
      if (MediaQuery.of(context).disableAnimations) return hijo;
      final entrada = CurvedAnimation(
        parent: animacion,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.06, 0)).animate(secundaria),
        child: FadeTransition(
          opacity: entrada,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.18, 0), end: Offset.zero).animate(entrada),
            child: hijo,
          ),
        ),
      );
    },
  );
}
