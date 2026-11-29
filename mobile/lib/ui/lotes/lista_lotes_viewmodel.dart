import '../../core/errores.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../viewmodel_base.dart';

// Lógica de la lista de lotes: carga, filtro por etapa y cambios en vivo.
class ListaLotesViewModel extends ViewModelBase {
  final LotesRepository _repo;
  final String _productorId;
  final ConexionService _conexion;

  List<Lote> _todos = [];
  String? _etapa;
  String _busqueda = '';
  bool _cargando = true;
  String _error = '';
  bool _desactualizado = false;
  DateTime? _fechaCache;
  bool _estabaEnLinea = true;
  void Function()? _dejarDeEscuchar;

  ListaLotesViewModel(this._repo, this._productorId, this._conexion) {
    _estabaEnLinea = _conexion.enLinea;
    _conexion.addListener(_alCambiarConexion);
    _iniciar();
  }

  // Lotes mostrados: todos o solo los de la etapa elegida.
  // Lotes mostrados: los de la etapa elegida (si hay) que coincidan con lo buscado (si hay).
  List<Lote> get lotes {
    final texto = _busqueda.trim().toLowerCase();
    return _todos.where((l) {
      if (_etapa != null && l.estado != _etapa) return false;
      if (texto.isEmpty) return true;
      return l.codigo.toLowerCase().contains(texto) ||
          l.productoNombre.toLowerCase().contains(texto);
    }).toList();
  }

  String? get etapa => _etapa;
  String get busqueda => _busqueda;
  bool get hayLotes => _todos.isNotEmpty;
  bool get hayFiltros => _etapa != null || _busqueda.trim().isNotEmpty;
  bool get cargando => _cargando;
  String get error => _error;
  bool get desactualizado => _desactualizado;
  DateTime? get fechaCache => _fechaCache;

  // Anunciar y cancelar necesitan el servidor.
  bool get puedeAnunciar => _conexion.enLinea;

  Future<void> _iniciar() async {
    await cargar();
    _dejarDeEscuchar = await _repo.escuchar(_productorId, () => cargar(silencioso: true));
    // Si la pantalla se cerró mientras tanto, se deja de escuchar enseguida.
    if (cerrado) _dejarDeEscuchar?.call();
  }

  // Pide los lotes al servidor (o a la caché si no hay conexión).
  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      _cargando = true;
      notificar();
    }
    try {
      final r = await _repo.misLotes(_productorId);
      _todos = r.datos;
      _desactualizado = r.desactualizado;
      _fechaCache = r.fechaCache;
      _error = '';
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notificar();
  }

  void filtrar(String? etapa) {
    _etapa = etapa;
    notificar();
  }

  void buscar(String texto) {
    _busqueda = texto;
    notificar();
  }

  void limpiarFiltros() {
    _etapa = null;
    _busqueda = '';
    notificar();
  }

  // Cuando vuelve la conexión, se recargan los datos solos.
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
