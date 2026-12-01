import 'package:flutter/material.dart';

// Constantes de las etapas de un lote: orden, nombres, colores y factores de calidad.
// Etapas de un lote, en el orden en que ocurren.
const List<String> etapas = [
  'anunciado',
  'recibido',
  'en_control',
  'aceptado',
  'rechazado',
  'cancelado',
];

// Nombre de cada etapa para mostrar en pantalla.
const Map<String, String> etiquetaEtapa = {
  'anunciado': 'Anunciado',
  'recibido': 'Recibido',
  'en_control': 'En control',
  'aceptado': 'Aceptado',
  'rechazado': 'Rechazado',
  'cancelado': 'Cancelado',
};

// Color de cada etapa.
const Map<String, Color> colorEtapa = {
  'anunciado': Color(0xFF2563EB),
  'recibido': Color(0xFF7C3AED),
  'en_control': Color(0xFFEA580C),
  'aceptado': Color(0xFF16A34A),
  'rechazado': Color(0xFFDC2626),
  'cancelado': Color(0xFF64748B),
};

// Porcentaje del precio que se paga según la calidad.
const Map<String, double> factorCalidad = {
  'A': 1.0,
  'B': 0.7,
  'C': 0.4,
};
