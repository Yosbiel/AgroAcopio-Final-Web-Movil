import '../../core/json.dart';
import '../models/cuenta.dart';
import '../models/pago.dart';
import '../services/servidor_service.dart';
import 'respaldo.dart';

// La cuenta del productor y sus pagos.
class CuentaRepository {
  final ServidorService _servidor;
  final Respaldo _respaldo;
  CuentaRepository(this._servidor, this._respaldo);

  // Total acreditado, total pagado y saldo pendiente.
  Future<Resultado<Cuenta>> cuenta(String productorId) {
    return _respaldo.obtener<Cuenta>(
      clave: 'cuenta_$productorId',
      pedir: () => _servidor.uno('v_cuentas', productorId),
      convertir: (d) => Cuenta.fromJson(Map<String, dynamic>.from(d as Map)),
    );
  }

  // Pagos recibidos, del más reciente al más antiguo.
  Future<Resultado<List<Pago>>> pagos(String productorId) {
    return _respaldo.obtener<List<Pago>>(
      clave: 'pagos_$productorId',
      pedir: () => _servidor.lista('pagos',
          filtro: 'productor = "$productorId"', orden: '-created'),
      convertir: (d) => listaDe(d, Pago.fromJson),
    );
  }

  // Avisa cuando llega un pago o cambia un lote del productor (cambia su saldo).
  Future<void Function()> escuchar(String productorId, void Function() alCambiar) async {
    final bajaPagos = await _servidor.escuchar('pagos', (r) {
      if (texto(r['productor']) == productorId) alCambiar();
    });
    final bajaLotes = await _servidor.escuchar('lotes', (r) {
      if (texto(r['productor']) == productorId) alCambiar();
    });
    return () {
      bajaPagos();
      bajaLotes();
    };
  }
}
