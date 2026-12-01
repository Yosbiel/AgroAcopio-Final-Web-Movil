// Funciones para mostrar fechas, kilos y dinero, y para leer números escritos por el usuario.
String _dos(int n) => n.toString().padLeft(2, '0');

// Fecha de hoy como AAAA-MM-DD.
String hoyLocal() {
  final d = DateTime.now();
  return '${d.year}-${_dos(d.month)}-${_dos(d.day)}';
}

// Formato de fecha que entiende PocketBase.
String fechaParaServidor(DateTime d) =>
    '${d.year}-${_dos(d.month)}-${_dos(d.day)} 00:00:00.000Z';

// '2026-12-01 00:00:00.000Z' -> '01/12/2026'
String fmtDia(String? s) {
  if (s == null || s.length < 10) return '—';
  final p = s.substring(0, 10).split('-');
  if (p.length != 3) return '—';
  return '${p[2]}/${p[1]}/${p[0]}';
}

// Fecha y hora en la zona horaria del teléfono.
String fmtFechaHora(String? s) {
  if (s == null || s.isEmpty) return '—';
  final d = DateTime.tryParse(s.replaceFirst(' ', 'T'));
  if (d == null) return s;
  return fmtFechaCache(d);
}

// Fecha y hora de un DateTime: 26/11/2026 10:40
String fmtFechaCache(DateTime fecha) {
  final l = fecha.toLocal();
  return '${_dos(l.day)}/${_dos(l.month)}/${l.year} ${_dos(l.hour)}:${_dos(l.minute)}';
}

// 12.5 -> '12.5 kg' (sin ceros de más)
String fmtKg(double n) {
  final t = n.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  return '$t kg';
}

// 1234.5 -> '1234.50'
String fmtDinero(double n) => n.toStringAsFixed(2);

// Lee un número escrito por el usuario. Acepta '12,5' o '12.5'.
// Devuelve null si trae letras u otros símbolos.
double? parseNumero(String texto) {
  final t = texto.trim();
  if (!RegExp(r'^[+-]?(\d+([.,]\d*)?|[.,]\d+)$').hasMatch(t)) return null;
  return double.tryParse(t.replaceAll(',', '.'));
}
