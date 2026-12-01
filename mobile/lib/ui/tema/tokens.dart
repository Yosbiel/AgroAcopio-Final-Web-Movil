import 'package:flutter/material.dart';
import '../../core/estados.dart';

// Radios de esquina: siempre estos, en toda la app.
class Radios {
  static const double chico = 12;
  static const double medio = 14;
  static const double grande = 18;
  static const double extra = 22;
  static const double hoja = 26;
}

// Separaciones: siempre estas, en toda la app.
class Espacio {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

// Duraciones y curva de todas las animaciones (así se mueven todas igual).
class Mov {
  static const rapido = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const lento = Duration(milliseconds: 420);
  static const curva = Cubic(0.22, 1, 0.36, 1);
}

// Colores de la app (los mismos que el panel web), uno para el tema claro y otro para el oscuro.
@immutable
class AgroColores extends ThemeExtension<AgroColores> {
  final Color fondo;
  final Color tarjeta;
  final Color panel;
  final Color verde;
  final Color sobreVerde;
  final Color tinta;
  final Color suave;
  final Color borde;
  final Color malo;
  final Color ambar;
  final Color ambarOscuro;
  final Gradient cabecera;

  const AgroColores({
    required this.fondo,
    required this.tarjeta,
    required this.panel,
    required this.verde,
    required this.sobreVerde,
    required this.tinta,
    required this.suave,
    required this.borde,
    required this.malo,
    required this.ambar,
    required this.ambarOscuro,
    required this.cabecera,
  });

  static const claro = AgroColores(
    fondo: Color(0xFFF1F6F2),
    tarjeta: Color(0xFFFFFFFF),
    panel: Color(0xFFE8F2EB),
    verde: Color(0xFF15803D),
    sobreVerde: Color(0xFFFFFFFF),
    tinta: Color(0xFF12281A),
    suave: Color(0xFF67806F),
    borde: Color(0x2415803D),
    malo: Color(0xFFDC2626),
    ambar: Color(0xFFF0900F),
    ambarOscuro: Color(0xFFC2570C),
    cabecera: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0F3D22), Color(0xFF166534), Color(0xFF22A05A)],
    ),
  );

  static const oscuro = AgroColores(
    fondo: Color(0xFF0B1810),
    tarjeta: Color(0xFF132519),
    panel: Color(0xFF1D3A29),
    verde: Color(0xFF4ADE80),
    sobreVerde: Color(0xFF05250F),
    tinta: Color(0xFFE8F5EC),
    suave: Color(0xFF8FB09B),
    borde: Color(0x17FFFFFF),
    malo: Color(0xFFF87171),
    ambar: Color(0xFFF0900F),
    ambarOscuro: Color(0xFFC2570C),
    cabecera: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF06170D), Color(0xFF0F3A22), Color(0xFF14502D)],
    ),
  );

  @override
  AgroColores copyWith({
    Color? fondo,
    Color? tarjeta,
    Color? panel,
    Color? verde,
    Color? sobreVerde,
    Color? tinta,
    Color? suave,
    Color? borde,
    Color? malo,
    Color? ambar,
    Color? ambarOscuro,
    Gradient? cabecera,
  }) {
    return AgroColores(
      fondo: fondo ?? this.fondo,
      tarjeta: tarjeta ?? this.tarjeta,
      panel: panel ?? this.panel,
      verde: verde ?? this.verde,
      sobreVerde: sobreVerde ?? this.sobreVerde,
      tinta: tinta ?? this.tinta,
      suave: suave ?? this.suave,
      borde: borde ?? this.borde,
      malo: malo ?? this.malo,
      ambar: ambar ?? this.ambar,
      ambarOscuro: ambarOscuro ?? this.ambarOscuro,
      cabecera: cabecera ?? this.cabecera,
    );
  }

  @override
  AgroColores lerp(ThemeExtension<AgroColores>? other, double t) {
    if (other is! AgroColores) return this;
    return AgroColores(
      fondo: Color.lerp(fondo, other.fondo, t)!,
      tarjeta: Color.lerp(tarjeta, other.tarjeta, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      verde: Color.lerp(verde, other.verde, t)!,
      sobreVerde: Color.lerp(sobreVerde, other.sobreVerde, t)!,
      tinta: Color.lerp(tinta, other.tinta, t)!,
      suave: Color.lerp(suave, other.suave, t)!,
      borde: Color.lerp(borde, other.borde, t)!,
      malo: Color.lerp(malo, other.malo, t)!,
      ambar: Color.lerp(ambar, other.ambar, t)!,
      ambarOscuro: Color.lerp(ambarOscuro, other.ambarOscuro, t)!,
      cabecera: Gradient.lerp(cabecera, other.cabecera, t) ?? cabecera,
    );
  }
}

// Atajos para usar los colores y saber si el tema es oscuro o si hay que reducir el movimiento.
extension AgroTema on BuildContext {
  AgroColores get agro => Theme.of(this).extension<AgroColores>() ?? AgroColores.claro;
  bool get oscuro => Theme.of(this).brightness == Brightness.dark;
  bool get sinAnimaciones => MediaQuery.of(this).disableAnimations;
}

// Colores de las etapas en modo oscuro (más claros para que se lean).
const Map<String, Color> _etapaOscuro = {
  'anunciado': Color(0xFF93C5FD),
  'recibido': Color(0xFFC4B5FD),
  'en_control': Color(0xFFFDBA74),
  'aceptado': Color(0xFF86EFAC),
  'rechazado': Color(0xFFFCA5A5),
  'cancelado': Color(0xFFCBD5E1),
};

// Color de una etapa según el tema: en oscuro usa tonos más claros para que se lean.
Color colorDeEtapa(String etapa, bool oscuro) {
  final mapa = oscuro ? _etapaOscuro : colorEtapa;
  return mapa[etapa] ?? Colors.grey;
}
