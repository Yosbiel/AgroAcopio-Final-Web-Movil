import '../../core/json.dart';

// Un producto del catálogo con su precio vigente por kilo.
class Producto {
  final String id;
  final String nombre;
  final double precioKg;
  final int vidaUtilDias;

  const Producto({
    required this.id,
    required this.nombre,
    required this.precioKg,
    required this.vidaUtilDias,
  });

  factory Producto.fromJson(Map<String, dynamic> j) {
    return Producto(
      id: texto(j['id']),
      nombre: texto(j['nombre']),
      precioKg: numero(j['precio_kg']),
      vidaUtilDias: numero(j['vida_util_dias']).round(),
    );
  }
}
