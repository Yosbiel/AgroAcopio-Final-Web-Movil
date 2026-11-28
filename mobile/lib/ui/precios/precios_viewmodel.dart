import '../../core/errores.dart';
import '../../data/models/producto.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/services/conexion_service.dart';
import '../viewmodel_base.dart';

// Lógica de "Precios": productos con su precio vigente.
class PreciosViewModel extends ViewModelBase {
  final CatalogoRepository _repo;
  final ConexionService _conexion;

  List<Producto> _productos = [];
  bool _cargando = true;
  String _error = '';
  bool _desactualizado = false;
  DateTime? _fechaCache;
  bool _estabaEnLinea = true;
  void Function()? _dejarDeEscuchar;

  PreciosViewModel(this._repo, this._conexion) {
    _estabaEnLinea = _conexion.enLinea;
    _conexion.addListener(_alCambiarConexion);
    _iniciar();
  }

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;
  String get error => _error;
  bool get desactualizado => _desactualizado;
  DateTime? get fechaCache => _fechaCache;

  // El producto con el precio más alto (null si no hay productos).
  Producto? get mejorPagado {
    if (_productos.isEmpty) return null;
    return _productos.reduce((a, b) => a.precioKg >= b.precioKg ? a : b);
  }

  Future<void> _iniciar() async {
    await cargar();
    _dejarDeEscuchar = await _repo.escuchar(() => cargar(silencioso: true));
    if (cerrado) _dejarDeEscuchar?.call();
  }

  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      _cargando = true;
      notificar();
    }
    try {
      final r = await _repo.productos();
      _productos = r.datos;
      _desactualizado = r.desactualizado;
      _fechaCache = r.fechaCache;
      _error = '';
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notificar();
  }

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
