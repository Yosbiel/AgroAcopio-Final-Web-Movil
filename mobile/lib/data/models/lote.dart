import '../../core/json.dart';

// Un lote de un productor, tal como lo devuelve la vista v_lotes del servidor.
class Lote {
  final String id;
  final String codigo;
  final String productorId;
  final String productoId;
  final String productoNombre;
  final String estado;
  final double cantidadEstimada;
  final String fechaPrevista;
  final String fechaRecepcion;
  final double pesoBruto;
  final double pesoRecipiente;
  final double pesoNeto;
  final String calidad;
  final double precioKg;
  final double valor;
  final String vencimiento;
  final String motivoRechazo;
  final String creado;

  const Lote({
    required this.id,
    required this.codigo,
    required this.productorId,
    required this.productoId,
    required this.productoNombre,
    required this.estado,
    required this.cantidadEstimada,
    required this.fechaPrevista,
    required this.fechaRecepcion,
    required this.pesoBruto,
    required this.pesoRecipiente,
    required this.pesoNeto,
    required this.calidad,
    required this.precioKg,
    required this.valor,
    required this.vencimiento,
    required this.motivoRechazo,
    required this.creado,
  });

  factory Lote.fromJson(Map<String, dynamic> j) {
    return Lote(
      id: texto(j['id']),
      codigo: texto(j['codigo']),
      productorId: texto(j['productor']),
      productoId: texto(j['producto']),
      productoNombre: texto(j['producto_nombre']),
      estado: texto(j['estado']),
      cantidadEstimada: numero(j['cantidad_estimada']),
      fechaPrevista: texto(j['fecha_prevista']),
      fechaRecepcion: texto(j['fecha_recepcion']),
      pesoBruto: numero(j['peso_bruto']),
      pesoRecipiente: numero(j['peso_recipiente']),
      pesoNeto: numero(j['peso_neto']),
      calidad: texto(j['calidad']),
      precioKg: numero(j['precio_kg']),
      valor: numero(j['valor']),
      vencimiento: texto(j['vencimiento']),
      motivoRechazo: texto(j['motivo_rechazo']),
      creado: texto(j['created']),
    );
  }

  // Solo se puede cancelar mientras el lote siga anunciado.
  bool get puedeCancelar => estado == 'anunciado';

  // El lote ya llegó al centro y tiene pesos.
  bool get fuePesado => fechaRecepcion.isNotEmpty;

  bool get estaAceptado => estado == 'aceptado';
  bool get estaRechazado => estado == 'rechazado';
}
