// Los datos del productor que entró a la app (se guardan en el teléfono).
class Sesion {
  final String codigo;
  final String productorId;
  final String nombre;
  final String url;

  const Sesion({
    required this.codigo,
    required this.productorId,
    required this.nombre,
    required this.url,
  });
}
