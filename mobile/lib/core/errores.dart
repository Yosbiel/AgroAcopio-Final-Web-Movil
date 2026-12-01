import 'dart:async';
import 'dart:io';
import 'package:pocketbase/pocketbase.dart';

// Convierte los errores (red, servidor o validaciones) en mensajes en español.
// Error de validación propio: trae un mensaje listo para mostrar.
class ErrorValidacion implements Exception {
  final String mensaje;
  const ErrorValidacion(this.mensaje);

  @override
  String toString() => mensaje;
}

// Dice si el fallo es de red (sin conexión, servidor apagado o demasiado lento).
bool esErrorDeRed(Object e) {
  if (e is TimeoutException || e is SocketException) return true;
  if (e is ClientException) return e.statusCode == 0;
  return false;
}

// Par de patrón y texto: si el patrón aparece en un mensaje, se cambia por el texto en español.
class _Regla {
  final RegExp patron;
  final String texto;
  _Regla(this.patron, this.texto);
}

// Mensajes de PocketBase que llegan en inglés y su traducción.
final List<_Regla> _reglas = [
  _Regla(RegExp(r'Failed to delete record\. Make sure that the record is not part of a required relation reference\.?'), 'No se puede borrar: tiene registros asociados.'),
  _Regla(RegExp(r'Failed to load the submitted data due to invalid formatting\.?'), 'Los datos enviados no tienen un formato válido.'),
  _Regla(RegExp(r'Failed to find all relation records with the provided ids\.?'), 'El registro relacionado no existe.'),
  _Regla(RegExp(r'Something went wrong while processing your request\.?'), 'Ocurrió un error en el servidor. Inténtelo de nuevo.'),
  _Regla(RegExp(r"The requested resource wasn't found\.?"), 'No se encontró lo solicitado.'),
  _Regla(RegExp(r'Failed to create record\.?'), 'No se pudo crear el registro.'),
  _Regla(RegExp(r'Failed to update record\.?'), 'No se pudo guardar el cambio.'),
  _Regla(RegExp(r'Value must be unique\.?'), 'Ya existe un registro con ese valor.'),
  _Regla(RegExp(r'Cannot be blank\.?'), 'Este campo es obligatorio.'),
  _Regla(RegExp(r'Invalid value format\.?'), 'El formato no es válido.'),
  _Regla(RegExp(r'The length must be no more than (\d+) character\(s\)\.?'), r'No puede superar los $1 caracteres.'),
  _Regla(RegExp(r'Must be no greater than ([\d.]+)\.?'), r'No puede ser mayor que $1.'),
  _Regla(RegExp(r'Must be no less than ([\d.]+)\.?'), r'No puede ser menor que $1.'),
  _Regla(RegExp(r'Cannot exceed (\d+) file\(s\)\.?'), r'No puede superar los $1 archivos.'),
];

// Nombres de campos del servidor para mostrar.
const Map<String, String> _campos = {
  'codigo': 'Código',
  'nombre': 'Nombre',
  'telefono': 'Teléfono',
  'productor': 'Productor',
  'producto': 'Producto',
  'cantidad_estimada': 'Cantidad estimada',
  'fecha_prevista': 'Fecha prevista',
  'fotos': 'Fotos',
  'estado': 'Etapa',
};

String _traducir(String texto) {
  var r = texto;
  for (final regla in _reglas) {
    r = r.replaceAllMapped(regla.patron, (m) {
      final grupo = m.groupCount >= 1 ? (m.group(1) ?? '') : '';
      return regla.texto.replaceAll(r'$1', grupo);
    });
  }
  return r;
}

// Convierte cualquier error en un texto que el productor pueda entender.
// Los mensajes propios del servidor ya vienen en español.
String mensajeError(Object e) {
  if (e is ErrorValidacion) return e.mensaje;
  if (esErrorDeRed(e)) {
    return 'No se pudo conectar con el servidor. Revise la conexión.';
  }
  if (e is ClientException) {
    final base = (e.response['message'] ?? '').toString();
    final data = e.response['data'];
    final porCampo = <String>[];
    if (data is Map) {
      data.forEach((campo, valor) {
        final m = valor is Map ? valor['message'] : valor;
        final nombre = _campos[campo.toString()] ?? campo.toString();
        porCampo.add('$nombre: ${_traducir(m.toString())}');
      });
    }
    // 'Failed to create record' no aporta nada si ya tenemos el detalle por campo.
    if (porCampo.isNotEmpty &&
        RegExp(r'^Failed to (create|update) record', caseSensitive: false)
            .hasMatch(base)) {
      return porCampo.join(' ');
    }
    final principal = base.isEmpty ? 'Error inesperado.' : _traducir(base);
    return porCampo.isEmpty ? principal : '$principal ${porCampo.join(' ')}';
  }
  return e.toString().replaceFirst('Exception: ', '');
}
