import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Un dato guardado y el momento en que se guardó.
class EntradaCache {
  final dynamic datos;
  final DateTime fecha;
  const EntradaCache(this.datos, this.fecha);
}

// Guarda en el teléfono el último dato conocido para poder verlo sin conexión.
class CacheService {
  final SharedPreferences _prefs;
  CacheService(this._prefs);

  static Future<CacheService> crear() async {
    return CacheService(await SharedPreferences.getInstance());
  }

  // Guarda datos (listas o mapas JSON) junto con la fecha actual.
  Future<void> guardar(String clave, Object datos) async {
    final texto = jsonEncode({
      'fecha': DateTime.now().toIso8601String(),
      'datos': datos,
    });
    await _prefs.setString(clave, texto);
  }

  // Lee lo guardado; devuelve null si no hay nada.
  EntradaCache? leer(String clave) {
    final texto = _prefs.getString(clave);
    if (texto == null) return null;
    try {
      final m = jsonDecode(texto) as Map<String, dynamic>;
      return EntradaCache(m['datos'], DateTime.parse(m['fecha'] as String));
    } catch (_) {
      return null;
    }
  }

  String? leerTexto(String clave) => _prefs.getString(clave);

  Future<void> guardarTexto(String clave, String valor) async {
    await _prefs.setString(clave, valor);
  }

  Future<void> borrar(String clave) async {
    await _prefs.remove(clave);
  }

  // Borra todas las claves que empiezan con el prefijo.
  Future<void> borrarPorPrefijo(String prefijo) async {
    final claves = _prefs.getKeys().where((k) => k.startsWith(prefijo)).toList();
    for (final k in claves) {
      await _prefs.remove(k);
    }
  }
}
