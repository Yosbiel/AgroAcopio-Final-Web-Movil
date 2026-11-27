import '../../core/errores.dart';
import '../services/cache_service.dart';
import '../services/conexion_service.dart';

// Resultado de una consulta: los datos y si vienen del teléfono (desactualizados).
class Resultado<T> {
  final T datos;
  final bool desactualizado;
  final DateTime? fechaCache;
  const Resultado(this.datos, this.desactualizado, this.fechaCache);
}

// Regla común de todos los repositorios:
// primero se pide al servidor y se guarda el resultado;
// si falla la red, se devuelve lo último guardado.
class Respaldo {
  final CacheService cache;
  final ConexionService conexion;
  Respaldo(this.cache, this.conexion);

  Future<Resultado<T>> obtener<T>({
    required String clave,
    required Future<Object> Function() pedir,
    required T Function(Object datos) convertir,
  }) async {
    try {
      final datos = await pedir();
      await cache.guardar(clave, datos);
      conexion.reportar(true);
      return Resultado(convertir(datos), false, null);
    } catch (e) {
      if (!esErrorDeRed(e)) rethrow;
      conexion.reportar(false);
      final guardado = cache.leer(clave);
      if (guardado == null) rethrow;
      return Resultado(convertir(guardado.datos), true, guardado.fecha);
    }
  }
}
