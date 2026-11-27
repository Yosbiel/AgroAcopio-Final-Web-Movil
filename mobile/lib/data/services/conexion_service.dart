import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/config.dart';
import 'servidor_service.dart';

// Sabe si el servidor responde. Las pantallas lo observan para avisar
// "sin conexión" y para recargar solas cuando la conexión vuelve.
class ConexionService extends ChangeNotifier {
  final ServidorService _servidor;
  Timer? _temporizador;
  bool _enLinea = true;

  ConexionService(this._servidor);

  bool get enLinea => _enLinea;

  // Empieza a comprobar el servidor cada cierto tiempo.
  void iniciar() {
    _temporizador?.cancel();
    comprobar();
    _temporizador = Timer.periodic(Config.intervaloConexion, (_) => comprobar());
  }

  void detener() {
    _temporizador?.cancel();
    _temporizador = null;
  }

  Future<void> comprobar() async {
    if (!_servidor.configurado) return;
    reportar(await _servidor.responde());
  }

  // Los repositorios avisan aquí cuando una petición sale bien o falla por la red.
  void reportar(bool enLinea) {
    if (enLinea != _enLinea) {
      _enLinea = enLinea;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }
}
