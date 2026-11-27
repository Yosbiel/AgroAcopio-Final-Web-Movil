import 'package:http/http.dart' as http;
import '../../core/formato.dart';
import '../../core/json.dart';
import '../models/evento.dart';
import '../models/lote.dart';
import '../services/servidor_service.dart';
import 'respaldo.dart';

// Todo lo que la app hace con los lotes del productor.
class LotesRepository {
  final ServidorService _servidor;
  final Respaldo _respaldo;
  LotesRepository(this._servidor, this._respaldo);

  // Lista de lotes del productor, del más nuevo al más viejo.
  Future<Resultado<List<Lote>>> misLotes(String productorId) {
    return _respaldo.obtener<List<Lote>>(
      clave: 'lotes_$productorId',
      pedir: () => _servidor.lista('v_lotes',
          filtro: 'productor = "$productorId"', orden: '-created'),
      convertir: (d) => listaDe(d, Lote.fromJson),
    );
  }

  // Un lote con todos sus datos calculados.
  Future<Resultado<Lote>> detalle(String loteId) {
    return _respaldo.obtener<Lote>(
      clave: 'detalle_$loteId',
      pedir: () => _servidor.uno('v_lotes', loteId),
      convertir: (d) => Lote.fromJson(Map<String, dynamic>.from(d as Map)),
    );
  }

  // Cambios de etapa del lote, del primero al último.
  Future<Resultado<List<Evento>>> eventos(String loteId) {
    return _respaldo.obtener<List<Evento>>(
      clave: 'eventos_$loteId',
      pedir: () => _servidor.lista('eventos',
          filtro: 'lote = "$loteId"', orden: 'created'),
      convertir: (d) => listaDe(d, Evento.fromJson),
    );
  }

  // Anuncia una entrega nueva. El servidor devuelve el lote con su código.
  Future<Lote> anunciar({
    required String productorId,
    required String productoId,
    required double cantidad,
    required DateTime fecha,
    List<String> rutasFotos = const [],
  }) async {
    final fotos = <http.MultipartFile>[];
    for (final ruta in rutasFotos) {
      fotos.add(await http.MultipartFile.fromPath('fotos', ruta));
    }
    final r = await _servidor.crear(
      'lotes',
      {
        'productor': productorId,
        'producto': productoId,
        'cantidad_estimada': cantidad,
        'fecha_prevista': fechaParaServidor(fecha),
      },
      archivos: fotos,
    );
    return Lote.fromJson(r);
  }

  // Cancela un anuncio (el servidor solo lo permite mientras esté anunciado).
  Future<void> cancelar(String loteId) async {
    await _servidor.actualizar('lotes', loteId, {'estado': 'cancelado'});
  }

  // Avisa cuando cambia cualquier lote de este productor.
  Future<void Function()> escuchar(String productorId, void Function() alCambiar) {
    return _servidor.escuchar('lotes', (r) {
      if (texto(r['productor']) == productorId) alCambiar();
    });
  }

  // Avisa cuando cambia un lote concreto.
  Future<void Function()> escucharLote(String loteId, void Function() alCambiar) {
    return _servidor.escuchar('lotes', (r) {
      if (texto(r['id']) == loteId) alCambiar();
    });
  }
}
