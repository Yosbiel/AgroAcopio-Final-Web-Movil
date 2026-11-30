import 'package:flutter/material.dart';
import '../core/formato.dart';
import '../core/json.dart';
import '../data/services/conexion_service.dart';
import '../data/services/servidor_service.dart';
import 'widgets/toast_agro.dart';

// Un aviso para el productor: el texto, de qué tipo es y qué icono lleva.
class Novedad {
  final String texto;
  final TipoToast tipo;
  final IconData icono;
  const Novedad(this.texto, this.tipo, this.icono);
}

// Escucha los cambios que hace el centro MIENTRAS el productor tiene la app abierta
// y se los avisa ("su lote fue aceptado", "se registró un pago"...).
// También marca con un punto las pestañas donde hay algo nuevo que todavía no vio.
// No son notificaciones push: solo aparecen dentro de la app, cuando está abierta.
class NovedadesService extends ChangeNotifier {
  final ServidorService _servidor;
  final ConexionService _conexion;

  // Quien muestra el aviso en pantalla (se conecta en main.dart).
  void Function(Novedad)? alNovedad;

  // Pestaña que se está viendo ahora (0 lotes, 1 cuenta, 2 precios). Ahí no se marca punto.
  int pestanaActiva = 0;

  String? _productorId;
  bool _suscrito = false;
  bool _suscribiendo = false;
  final List<void Function()> _bajas = [];
  final Set<int> _pendientes = {};
  final Map<String, DateTime> _ignorados = {};
  final Map<String, double> _precios = {};

  NovedadesService(this._servidor, this._conexion) {
    _conexion.addListener(_alCambiarConexion);
  }

  bool tienePendiente(int pestana) => _pendientes.contains(pestana);

  // Se llama al entrar a una pestaña: ya vio lo nuevo.
  void verPestana(int pestana) {
    pestanaActiva = pestana;
    if (_pendientes.remove(pestana)) notifyListeners();
  }

  // Cuando el propio productor hace un cambio desde el teléfono (por ejemplo, cancelar un anuncio),
  // no hace falta avisarle de ese mismo cambio cuando regrese del servidor.
  void ignorarLote(String loteId) {
    _ignorados[loteId] = DateTime.now().add(const Duration(seconds: 8));
  }

  Future<void> iniciar(String productorId) async {
    detener();
    _productorId = productorId;
    await _suscribir();
  }

  void detener() {
    for (final baja in _bajas) {
      baja();
    }
    _bajas.clear();
    _suscrito = false;
    _productorId = null;
    _precios.clear();
    _ignorados.clear();
    if (_pendientes.isNotEmpty) {
      _pendientes.clear();
      notifyListeners();
    }
  }

  // Si la conexión vuelve y la suscripción había fallado, se intenta de nuevo.
  void _alCambiarConexion() {
    if (_conexion.enLinea && !_suscrito && _productorId != null) _suscribir();
  }

  Future<void> _suscribir() async {
    final id = _productorId;
    if (id == null || _suscribiendo) return;
    _suscribiendo = true;
    await _cargarPrecios();
    final bajas = <void Function()?>[
      await _servidor.escucharEventos('lotes', _alLote),
      await _servidor.escucharEventos('pagos', _alPago),
      await _servidor.escucharEventos('productos', _alProducto),
    ];
    _suscribiendo = false;

    // Si mientras tanto se cerró la sesión o alguna falló, se deshace todo.
    final todasBien = bajas.every((b) => b != null);
    if (_productorId != id || !todasBien) {
      for (final b in bajas) {
        b?.call();
      }
      return;
    }
    _bajas.addAll(bajas.whereType<void Function()>());
    _suscrito = true;
  }

  // Guarda los precios actuales para poder avisar cuando cambien.
  Future<void> _cargarPrecios() async {
    try {
      final filas = await _servidor.lista('productos');
      for (final f in filas) {
        _precios[texto(f['id'])] = numero(f['precio_kg']);
      }
    } catch (_) {
      // Sin precios previos simplemente no se avisa del primer cambio.
    }
  }

  void _alLote(String accion, Map<String, dynamic> r) {
    if (accion != 'update' || texto(r['productor']) != _productorId) return;
    final id = texto(r['id']);
    final hasta = _ignorados.remove(id);
    if (hasta != null && DateTime.now().isBefore(hasta)) return;

    final codigo = texto(r['codigo']);
    final estado = texto(r['estado']);
    final novedad = switch (estado) {
      'recibido' => Novedad('Su lote $codigo llegó al centro y fue pesado.', TipoToast.info, Icons.move_to_inbox_rounded),
      'en_control' => Novedad('Su lote $codigo está en control de calidad.', TipoToast.info, Icons.fact_check_rounded),
      'aceptado' => Novedad('Su lote $codigo fue aceptado con calidad ${texto(r['calidad'])}.', TipoToast.exito, Icons.verified_rounded),
      'rechazado' => Novedad('Su lote $codigo fue rechazado: ${texto(r['motivo_rechazo'])}', TipoToast.error, Icons.block_rounded),
      'cancelado' => Novedad('El anuncio del lote $codigo fue cancelado.', TipoToast.aviso, Icons.cancel_rounded),
      _ => null,
    };
    // Un lote aceptado también cambia la cuenta (pestaña 1).
    if (novedad != null) _emitir(novedad, estado == 'aceptado' ? [0, 1] : [0]);
  }

  void _alPago(String accion, Map<String, dynamic> r) {
    if (accion != 'create' || texto(r['productor']) != _productorId) return;
    final monto = fmtDinero(numero(r['monto']));
    _emitir(Novedad('Se registró un pago de $monto en su cuenta.', TipoToast.exito, Icons.payments_rounded), [1]);
  }

  void _alProducto(String accion, Map<String, dynamic> r) {
    if (accion == 'delete') return;
    final id = texto(r['id']);
    final nombre = texto(r['nombre']);
    final precio = numero(r['precio_kg']);
    final antes = _precios[id];
    _precios[id] = precio;

    if (accion == 'create') {
      _emitir(
        Novedad('Nuevo producto en el catálogo: $nombre (${fmtDinero(precio)} por kg).', TipoToast.info, Icons.sell_rounded),
        [2],
      );
    } else if (antes != null && (antes - precio).abs() > 0.0001) {
      _emitir(
        Novedad('El precio de $nombre cambió a ${fmtDinero(precio)} por kg.', TipoToast.aviso, Icons.sell_rounded),
        [2],
      );
    }
  }

  // Muestra el aviso y marca las pestañas que no se están viendo.
  void _emitir(Novedad novedad, List<int> pestanas) {
    alNovedad?.call(novedad);
    var cambio = false;
    for (final p in pestanas) {
      if (p != pestanaActiva && _pendientes.add(p)) cambio = true;
    }
    if (cambio) notifyListeners();
  }

  @override
  void dispose() {
    _conexion.removeListener(_alCambiarConexion);
    detener();
    super.dispose();
  }
}
