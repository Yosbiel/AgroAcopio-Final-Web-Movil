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
  String? _errorProducto;
  String? _errorCantidad;
  String? _errorFecha;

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
  String? get errorProducto => _errorProducto;
  String? get errorCantidad => _errorCantidad;
  String? get errorFecha => _errorFecha;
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
    _errorProducto = null;
    notificar();
  }

  // Al escribir la cantidad se quita su error.
  void limpiarErrorCantidad() {
    if (_errorCantidad != null) {
      _errorCantidad = null;
      notificar();
    }
  }

  void elegirFecha(DateTime fecha) {
    _fecha = _soloFecha(fecha);
    _errorFecha = null;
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

    // Cada error aparece bajo su campo.
    _errorProducto = _productoId == null ? 'Elija el producto.' : null;
    _errorCantidad = (cantidad == null || cantidad <= 0)
        ? 'Escriba un número mayor que cero (por ejemplo 120 o 85,5).'
        : null;
    _errorFecha = _fecha.isBefore(hoy) ? 'La fecha prevista no puede ser anterior a hoy.' : null;
    _error = _fotos.length > Config.maxFotos
        ? 'Solo se pueden adjuntar ${Config.maxFotos} fotos.'
        : '';
    if (_errorProducto != null || _errorCantidad != null || _errorFecha != null || _error.isNotEmpty) {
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
