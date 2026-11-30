import '../../core/errores.dart';
import '../../data/models/evento.dart';
import '../../data/models/lote.dart';
import '../../data/repositories/lotes_repository.dart';
import '../../data/services/conexion_service.dart';
import '../novedades_service.dart';
import '../viewmodel_base.dart';

// Lógica del detalle de un lote: datos, línea de tiempo y cancelación.
class DetalleLoteViewModel extends ViewModelBase {
  final LotesRepository _repo;
  final ConexionService _conexion;
  final NovedadesService _novedades;

  Lote _lote;
  List<Evento> _eventos = [];
  bool _cargando = true;
  String _error = '';
  String _errorAccion = '';
  bool _desactualizado = false;
  DateTime? _fechaCache;
  bool _cancelando = false;
  bool _estabaEnLinea = true;
  void Function()? _dejarDeEscuchar;

  // Empieza con el lote que ya venía de la lista y luego lo actualiza.
  DetalleLoteViewModel(this._repo, this._conexion, this._novedades, Lote loteInicial)
      : _lote = loteInicial {
    _estabaEnLinea = _conexion.enLinea;
    _conexion.addListener(_alCambiarConexion);
    _iniciar();
  }

  Lote get lote => _lote;
  List<Evento> get eventos => _eventos;
  bool get cargando => _cargando;
  String get error => _error;
  String get errorAccion => _errorAccion;
  bool get desactualizado => _desactualizado;
  DateTime? get fechaCache => _fechaCache;
  bool get cancelando => _cancelando;

  // Cancelar necesita el servidor y solo vale mientras el lote siga anunciado.
  bool get puedeCancelar => _lote.puedeCancelar && _conexion.enLinea && !_cancelando;
  bool get sinConexion => !_conexion.enLinea;

  Future<void> _iniciar() async {
    await cargar();
    _dejarDeEscuchar = await _repo.escucharLote(_lote.id, () => cargar(silencioso: true));
    if (cerrado) _dejarDeEscuchar?.call();
  }

  // Pide al servidor el lote y su historial (o usa lo guardado si no hay red).
  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      _cargando = true;
      notificar();
    }
    _error = '';
    var viejo = false;
    DateTime? fecha;

    try {
      final r = await _repo.detalle(_lote.id);
      _lote = r.datos;
      viejo = r.desactualizado;
      fecha = r.fechaCache;
    } catch (e) {
      if (esErrorDeRed(e)) {
        viejo = true; // se sigue mostrando el lote que venía de la lista
      } else {
        _error = mensajeError(e);
      }
    }

    try {
      final r = await _repo.eventos(_lote.id);
      _eventos = r.datos;
      if (r.desactualizado) {
        viejo = true;
        fecha ??= r.fechaCache;
      }
    } catch (e) {
      if (esErrorDeRed(e)) {
        viejo = true;
      } else if (_error.isEmpty) {
        _error = mensajeError(e);
      }
    }

    _desactualizado = viejo;
    _fechaCache = fecha;
    _cargando = false;
    notificar();
  }

  // Cancela el anuncio. Devuelve true si el servidor lo aceptó.
  Future<bool> cancelar() async {
    _cancelando = true;
    _errorAccion = '';
    notificar();
    var ok = false;
    // El propio productor canceló: no hace falta avisarle del mismo cambio cuando regrese del servidor.
    _novedades.ignorarLote(_lote.id);
    try {
      await _repo.cancelar(_lote.id);
      ok = true;
      await cargar(silencioso: true);
    } catch (e) {
      _errorAccion = mensajeError(e);
    }
    _cancelando = false;
    notificar();
    return ok;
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
