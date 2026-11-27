import '../../core/json.dart';

// La cuenta de un productor: lo acreditado, lo pagado y lo que se le debe.
class Cuenta {
  final String id;
  final String codigo;
  final String nombre;
  final double acreditado;
  final double pagado;
  final double saldo;

  const Cuenta({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.acreditado,
    required this.pagado,
    required this.saldo,
  });

  factory Cuenta.fromJson(Map<String, dynamic> j) {
    return Cuenta(
      id: texto(j['id']),
      codigo: texto(j['codigo']),
      nombre: texto(j['nombre']),
      acreditado: numero(j['acreditado']),
      pagado: numero(j['pagado']),
      saldo: numero(j['saldo']),
    );
  }
}
