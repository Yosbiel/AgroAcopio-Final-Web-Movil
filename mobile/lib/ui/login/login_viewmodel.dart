import '../../core/errores.dart';
import '../../data/repositories/sesion_repository.dart';
import '../sesion_viewmodel.dart';
import '../viewmodel_base.dart';

// Lógica de la pantalla de entrada: valida los datos y comprueba el código.
class LoginViewModel extends ViewModelBase {
  final SesionRepository _repo;
  final SesionViewModel _sesionVm;

  bool _ocupado = false;
  String _error = '';

  LoginViewModel(this._repo, this._sesionVm);

  bool get ocupado => _ocupado;
  String get error => _error;

  // Dirección usada la última vez, para rellenar el campo.
  String get urlGuardada => _repo.urlGuardada();

  Future<void> entrar(String codigoEscrito, String urlEscrita) async {
    final codigo = codigoEscrito.trim().toUpperCase();
    final url = urlEscrita.trim();

    // Validaciones antes de molestar al servidor.
    if (codigo.isEmpty) {
      _error = 'Escriba su código de productor.';
      notificar();
      return;
    }
    if (!RegExp(r'^[A-Z0-9-]+$').hasMatch(codigo)) {
      _error = 'El código solo lleva letras, números y guiones.';
      notificar();
      return;
    }
    if (url.isEmpty) {
      _error = 'Escriba la dirección del servidor.';
      notificar();
      return;
    }

    _ocupado = true;
    _error = '';
    notificar();
    try {
      final sesion = await _repo.entrar(codigo, url);
      _sesionVm.establecer(sesion);
    } catch (e) {
      _error = mensajeError(e);
    }
    _ocupado = false;
    notificar();
  }
}
