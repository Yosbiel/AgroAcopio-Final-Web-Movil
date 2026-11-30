import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../../core/config.dart';
import '../../core/errores.dart';

// Único lugar de la app que habla con PocketBase (usa el SDK oficial).
class ServidorService {
  PocketBase? _pb;
  String url = '';

  bool get configurado => _pb != null;

  // Define a qué servidor se conecta la app.
  void configurar(String direccion) {
    url = _limpiarUrl(direccion);
    _pb = PocketBase(url);
  }

  PocketBase get _cliente {
    final c = _pb;
    if (c == null) {
      throw const ErrorValidacion('Falta indicar la dirección del servidor.');
    }
    return c;
  }

  // Quita barras finales y agrega http:// si hace falta.
  String _limpiarUrl(String direccion) {
    var u = direccion.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (!u.startsWith('http://') && !u.startsWith('https://')) {
      u = 'http://$u';
    }
    return u;
  }

  // Dice si el servidor está respondiendo ahora mismo.
  Future<bool> responde() async {
    try {
      await _cliente.health.check().timeout(Config.esperaPeticion);
      return true;
    } catch (_) {
      return false;
    }
  }

  // Lista de registros de una colección o vista, con filtro y orden opcionales.
  Future<List<Map<String, dynamic>>> lista(String coleccion,
      {String? filtro, String? orden}) async {
    final r = await _cliente
        .collection(coleccion)
        .getFullList(filter: filtro, sort: orden)
        .timeout(Config.esperaPeticion);
    return r.map((x) => x.toJson()).toList();
  }

  // Un solo registro por su id.
  Future<Map<String, dynamic>> uno(String coleccion, String id) async {
    final r = await _cliente
        .collection(coleccion)
        .getOne(id)
        .timeout(Config.esperaPeticion);
    return r.toJson();
  }

  // Crea un registro (con archivos opcionales).
  Future<Map<String, dynamic>> crear(String coleccion, Map<String, dynamic> datos,
      {List<http.MultipartFile> archivos = const []}) async {
    final espera =
        archivos.isEmpty ? Config.esperaPeticion : Config.esperaSubida;
    final r = await _cliente
        .collection(coleccion)
        .create(body: datos, files: archivos)
        .timeout(espera);
    return r.toJson();
  }

  // Modifica un registro.
  Future<Map<String, dynamic>> actualizar(
      String coleccion, String id, Map<String, dynamic> datos) async {
    final r = await _cliente
        .collection(coleccion)
        .update(id, body: datos)
        .timeout(Config.esperaPeticion);
    return r.toJson();
  }

  // Igual que `escuchar`, pero además dice qué pasó ('create', 'update' o 'delete').
  // Devuelve null si no se pudo suscribir (por ejemplo, sin conexión).
  Future<void Function()?> escucharEventos(String coleccion,
      void Function(String accion, Map<String, dynamic> registro) alCambiar) async {
    try {
      final baja = await _cliente.collection(coleccion).subscribe('*', (e) {
        final r = e.record;
        if (r != null) alCambiar(e.action ?? '', r.toJson());
      });
      return () {
        baja();
      };
    } catch (_) {
      return null;
    }
  }

  // Avisa cada vez que cambia algo en la colección (tiempo real).
  // Devuelve una función para dejar de escuchar.
  Future<void Function()> escuchar(String coleccion,
      void Function(Map<String, dynamic> registro) alCambiar) async {
    try {
      final baja = await _cliente.collection(coleccion).subscribe('*', (e) {
        final r = e.record;
        if (r != null) alCambiar(r.toJson());
      });
      return () {
        baja();
      };
    } catch (_) {
      // Sin conexión no hay tiempo real; la app sigue funcionando con recargas.
      return () {};
    }
  }
}
