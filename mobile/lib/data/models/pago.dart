import '../../core/json.dart';

// Un pago recibido por el productor.
class Pago {
  final String id;
  final double monto;
  final String creado;

  const Pago({required this.id, required this.monto, required this.creado});

  factory Pago.fromJson(Map<String, dynamic> j) {
    return Pago(
      id: texto(j['id']),
      monto: numero(j['monto']),
      creado: texto(j['created']),
    );
  }
}
