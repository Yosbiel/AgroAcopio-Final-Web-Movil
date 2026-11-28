import '../../core/errores.dart';
import '../../data/models/cuenta.dart';
import '../../data/models/pago.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../data/services/conexion_service.dart';
import '../viewmodel_base.dart';

// Lógica de "Mi cuenta": totales y pagos recibidos.
class CuentaViewModel extends ViewModelBase {
  final CuentaRepository _repo;
  final String _productorId;
  final ConexionService _conexion;

  Cuenta? _cuenta;
  List<Pago> _pagos = [];
  bool _cargando = true;
  String _error = '';
  bool _desactualizado = false;
  DateTime? _fechaCache;
  bool _estabaEnLinea = true;
  void Function()? _dejarDeEscuchar;

  CuentaViewModel(this._repo, this._productorId, this._conexion) {
    _estabaEnLinea = _conexion.enLinea;
    _conexion.addListener(_alCambiarConexion);
    _iniciar();
  }

  Cuenta? get cuenta => _cuenta;
  List<Pago> get pagos => _pagos;
  bool get cargando => _cargando;
  String get error => _error;
  bool get desactualizado => _desactualizado;
  DateTime? get fechaCache => _fechaCache;

  Future<void> _iniciar() async {
    await cargar();
    _dejarDeEscuchar = await _repo.escuchar(_productorId, () => cargar(silencioso: true));
    if (cerrado) _dejarDeEscuchar?.call();
  }

  // Pide la cuenta y los pagos (o usa lo guardado si no hay conexión).
  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      _cargando = true;
      notificar();
    }
    _error = '';
    var viejo = false;
    DateTime? fecha;

    try {
      final r = await _repo.cuenta(_productorId);
      _cuenta = r.datos;
      viejo = r.desactualizado;
      fecha = r.fechaCache;
    } catch (e) {
      _error = mensajeError(e);
    }

    try {
      final r = await _repo.pagos(_productorId);
      _pagos = r.datos;
      if (r.desactualizado) {
        viejo = true;
        fecha ??= r.fechaCache;
      }
    } catch (e) {
      if (_error.isEmpty) _error = mensajeError(e);
    }

    _desactualizado = viejo;
    _fechaCache = fecha;
    _cargando = false;
    notificar();
  }

  // Cuando vuelve la conexión se recarga solo.
  void _alCambiarConexion() {
    final volvio = _conexion.enLinea && !_estabaEnLinea;
    _estabaEnLinea = _conexion.enLinea;
    if (volvio) cargar(silencioso: true);
    notificar();
  }

  @override
  void dispose() {
    _conexion.removeListener(_alCambiarConexion);
    _dejarDeEscuchar?.call();
    super.dispose();
  }
}
