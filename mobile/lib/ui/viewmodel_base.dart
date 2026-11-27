import 'package:flutter/foundation.dart';

// Base de todos los ViewModels. Evita avisar a la pantalla cuando ya fue cerrada.
abstract class ViewModelBase extends ChangeNotifier {
  bool _cerrado = false;

  bool get cerrado => _cerrado;

  // Avisa a la pantalla que debe redibujarse (solo si sigue abierta).
  void notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
