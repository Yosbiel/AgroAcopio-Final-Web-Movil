import '../../core/errores.dart';
import '../../data/repositories/sesion_repository.dart';
import '../sesion_viewmodel.dart';
import '../viewmodel_base.dart';

// Lógica de la pantalla de entrada: valida los datos y comprueba el código.
// Cada campo tiene su propio error para mostrarlo justo debajo.
class LoginViewModel extends ViewModelBase {
  final SesionRepository _repo;
  final SesionViewModel _sesionVm;

  bool _ocupado = false;
  String? _errorCodigo;
  String? _errorUrl;
  String _error = '';

  LoginViewModel(this._repo, this._sesionVm);

  bool get ocupado => _ocupado;
  String? get errorCodigo => _errorCodigo;
  String? get errorUrl => _errorUrl;

  // Error general (por ejemplo, el servidor no responde).
  String get error => _error;

  // Dirección usada la última vez, para rellenar el campo.
  String get urlGuardada => _repo.urlGuardada();

  // Al escribir se quita el error del campo.
  void limpiarErrorCodigo() {
    if (_errorCodigo != null || _error.isNotEmpty) {
      _errorCodigo = null;
      _error = '';
      notificar();
    }
  }

  void limpiarErrorUrl() {
    if (_errorUrl != null || _error.isNotEmpty) {
      _errorUrl = null;
      _error = '';
      notificar();
    }
  }

  Future<void> entrar(String codigoEscrito, String urlEscrita) async {
    final codigo = codigoEscrito.trim().toUpperCase();
    final url = urlEscrita.trim();

    // Validaciones antes de molestar al servidor.
    _errorCodigo = null;
    _errorUrl = null;
    _error = '';
    if (codigo.isEmpty) {
      _errorCodigo = 'Escriba su código de productor.';
    } else if (!RegExp(r'^[A-Z0-9-]+$').hasMatch(codigo)) {
      _errorCodigo = 'El código solo lleva letras, números y guiones.';
    }
    if (url.isEmpty) {
      _errorUrl = 'Escriba la dirección del servidor.';
    }
    if (_errorCodigo != null || _errorUrl != null) {
      notificar();
      return;
    }

    _ocupado = true;
    notificar();
    try {
      final sesion = await _repo.entrar(codigo, url);
      _sesionVm.establecer(sesion);
    } on ErrorValidacion catch (e) {
      // "Ese código no existe": se muestra bajo el campo del código.
      _errorCodigo = e.mensaje;
    } catch (e) {
      _error = mensajeError(e);
    }
    _ocupado = false;
    notificar();
  }
}
