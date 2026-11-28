import '../../core/config.dart';
import '../../core/errores.dart';
import '../../core/formato.dart';
import '../../data/models/lote.dart';
import '../../data/models/producto.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../viewmodel_base.dart';

// Lógica de la pantalla para anunciar una entrega.
class AnunciarViewModel extends ViewModelBase {
  final LotesRepository _lotes;
  final CatalogoRepository _catalogo;
  final String _productorId;
  final ConexionService _conexion;

  List<Producto> _productos = [];
  bool _cargandoProductos = true;
  String _errorCarga = '';
  String? _productoId;
  DateTime _fecha = _soloFecha(DateTime.now());
  final List<String> _fotos = [];
  bool _enviando = false;
  String _error = '';

  AnunciarViewModel(this._lotes, this._catalogo, this._productorId, this._conexion) {
    _conexion.addListener(notificar);
    cargarProductos();
  }

  List<Producto> get productos => _productos;
  bool get cargandoProductos => _cargandoProductos;
  String get errorCarga => _errorCarga;
  String? get productoId => _productoId;
  DateTime get fecha => _fecha;
  List<String> get fotos => List.unmodifiable(_fotos);
  bool get enviando => _enviando;
  String get error => _error;
  bool get puedeAgregarFotos => _fotos.length < Config.maxFotos;

  // Anunciar necesita el servidor.
  bool get puedeEnviar => _conexion.enLinea && !_enviando;

  // Deja solo año, mes y día (sin hora).
  static DateTime _soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);

  // Carga los productos (del servidor o, sin conexión, de lo guardado).
  Future<void> cargarProductos() async {
    _cargandoProductos = true;
    _errorCarga = '';
    notificar();
    try {
      final r = await _catalogo.productos();
      _productos = r.datos;
    } catch (e) {
      _errorCarga = mensajeError(e);
    }
    _cargandoProductos = false;
    notificar();
  }

  void elegirProducto(String? id) {
    _productoId = id;
    notificar();
  }

  void elegirFecha(DateTime fecha) {
    _fecha = _soloFecha(fecha);
    notificar();
  }

  // Agrega fotos hasta el máximo permitido.
  void agregarFotos(List<String> rutas) {
    var sobraron = false;
    for (final ruta in rutas) {
      if (_fotos.length < Config.maxFotos) {
        _fotos.add(ruta);
      } else {
        sobraron = true;
      }
    }
    _error = sobraron ? 'Solo se pueden adjuntar ${Config.maxFotos} fotos.' : '';
    notificar();
  }

  void quitarFoto(int posicion) {
    if (posicion >= 0 && posicion < _fotos.length) _fotos.removeAt(posicion);
    notificar();
  }

  void mostrarError(String mensaje) {
    _error = mensaje;
    notificar();
  }

  // Valida los datos y los envía. Devuelve el lote creado (con su código) o null si falló.
  Future<Lote?> enviar(String cantidadEscrita) async {
    final cantidad = parseNumero(cantidadEscrita);
    final hoy = _soloFecha(DateTime.now());

    if (_productoId == null) {
      _error = 'Elija el producto.';
    } else if (cantidad == null || cantidad <= 0) {
      _error = 'La cantidad estimada debe ser un número mayor que cero.';
    } else if (_fecha.isBefore(hoy)) {
      _error = 'La fecha prevista no puede ser anterior a hoy.';
    } else if (_fotos.length > Config.maxFotos) {
      _error = 'Solo se pueden adjuntar ${Config.maxFotos} fotos.';
    } else {
      _error = '';
    }
    if (_error.isNotEmpty) {
      notificar();
      return null;
    }

    _enviando = true;
    notificar();
    Lote? creado;
    try {
      creado = await _lotes.anunciar(
        productorId: _productorId,
        productoId: _productoId!,
        cantidad: cantidad!,
        fecha: _fecha,
        rutasFotos: List.of(_fotos),
      );
    } catch (e) {
      _error = mensajeError(e);
    }
    _enviando = false;
    notificar();
    return creado;
  }

  @override
  void dispose() {
    _conexion.removeListener(notificar);
    super.dispose();
  }
}
