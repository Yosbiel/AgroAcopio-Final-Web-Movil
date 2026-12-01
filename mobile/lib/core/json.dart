// Lectura segura de los JSON del servidor: no falla si un valor llega nulo o con otro tipo.
// Funciones pequeñas para leer los JSON del servidor sin que fallen con valores nulos.

// Devuelve el valor como texto ('' si es null).
String texto(dynamic v) => v == null ? '' : v.toString();

// Devuelve el valor como número (0 si no se puede leer).
double numero(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(texto(v)) ?? 0;
}

// Convierte una lista JSON en una lista de objetos.
List<T> listaDe<T>(Object datos, T Function(Map<String, dynamic>) crear) {
  return (datos as List)
      .map((x) => crear(Map<String, dynamic>.from(x as Map)))
      .toList();
}
