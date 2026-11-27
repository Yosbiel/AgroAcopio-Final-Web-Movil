import '../../core/errores.dart';
import '../../core/json.dart';
import '../models/sesion.dart';
import '../services/cache_service.dart';
import '../services/servidor_service.dart';

// Guarda y recupera el productor que entró a la app.
class SesionRepository {
  final ServidorService _servidor;
  final CacheService _cache;
  SesionRepository(this._servidor, this._cache);

  // Prefijos de los datos guardados para el modo sin conexión.
  static const _prefijosCache = ['lotes_', 'detalle_', 'eventos_', 'cuenta_', 'pagos_', 'productos'];

  // Dirección del servidor usada la última vez (para no escribirla de nuevo).
  String urlGuardada() => _cache.leerTexto('sesion_url') ?? '';

  // Lee la sesión guardada. No usa la red, así que funciona sin conexión.
  Sesion? cargar() {
    final codigo = _cache.leerTexto('sesion_codigo');
    final id = _cache.leerTexto('sesion_id');
    final nombre = _cache.leerTexto('sesion_nombre');
    final url = _cache.leerTexto('sesion_url');
    if (codigo == null || id == null || nombre == null || url == null) return null;
    _servidor.configurar(url);
    return Sesion(codigo: codigo, productorId: id, nombre: nombre, url: _servidor.url);
  }

  // Comprueba el código en el servidor y guarda la sesión.
  Future<Sesion> entrar(String codigo, String url) async {
    _servidor.configurar(url);
    final filas = await _servidor.lista('productores', filtro: 'codigo = "$codigo"');
    if (filas.isEmpty) {
      throw const ErrorValidacion('Ese código de productor no existe.');
    }
    final fila = filas.first;
    final sesion = Sesion(
      codigo: texto(fila['codigo']),
      productorId: texto(fila['id']),
      nombre: texto(fila['nombre']),
      url: _servidor.url,
    );
    await _cache.guardarTexto('sesion_codigo', sesion.codigo);
    await _cache.guardarTexto('sesion_id', sesion.productorId);
    await _cache.guardarTexto('sesion_nombre', sesion.nombre);
    await _cache.guardarTexto('sesion_url', sesion.url);
    return sesion;
  }

  // Cierra la sesión y borra los datos guardados (la dirección del servidor se conserva).
  Future<void> salir() async {
    await _cache.borrar('sesion_codigo');
    await _cache.borrar('sesion_id');
    await _cache.borrar('sesion_nombre');
    for (final p in _prefijosCache) {
      await _cache.borrarPorPrefijo(p);
    }
  }
}
