import '../../core/json.dart';

// Un cambio de etapa de un lote (línea de tiempo).
class Evento {
  final String id;
  final String estadoAnterior;
  final String estadoNuevo;
  final String creado;

  const Evento({
    required this.id,
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.creado,
  });

  factory Evento.fromJson(Map<String, dynamic> j) {
    return Evento(
      id: texto(j['id']),
      estadoAnterior: texto(j['estado_anterior']),
      estadoNuevo: texto(j['estado_nuevo']),
      creado: texto(j['created']),
    );
  }
}
