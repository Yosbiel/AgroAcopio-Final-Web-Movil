import '../data/models/sesion.dart';
import '../data/repositories/sesion_repository.dart';
import '../data/services/conexion_service.dart';
import 'novedades_service.dart';
import 'viewmodel_base.dart';

// Estado global de la app: ¿hay un productor dentro o hay que pedir el código?
class SesionViewModel extends ViewModelBase {
  final SesionRepository _repo;
  final ConexionService _conexion;
  final NovedadesService _novedades;

  Sesion? _sesion;
  bool _cargando = true;

  SesionViewModel(this._repo, this._conexion, this._novedades);

  Sesion? get sesion => _sesion;
  bool get cargando => _cargando;

  // Se llama al abrir la app: recupera la sesión guardada (sin usar la red).
  void iniciar() {
    _sesion = _repo.cargar();
    _cargando = false;
    if (_sesion != null) {
      _conexion.iniciar();
      _novedades.iniciar(_sesion!.productorId);
    }
    notificar();
  }

  // Se llama cuando el login salió bien.
  void establecer(Sesion sesion) {
    _sesion = sesion;
    _conexion.iniciar();
    _novedades.iniciar(sesion.productorId);
    notificar();
  }

  Future<void> salir() async {
    _conexion.detener();
    _novedades.detener();
    await _repo.salir();
    _sesion = null;
    notificar();
  }
}
