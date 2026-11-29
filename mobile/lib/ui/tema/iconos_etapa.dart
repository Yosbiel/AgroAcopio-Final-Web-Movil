import 'package:flutter/material.dart';

// Icono de cada etapa del lote (se usa en las tarjetas de la lista).
IconData iconoDeEtapa(String etapa) {
  switch (etapa) {
    case 'anunciado':
      return Icons.campaign_rounded;
    case 'recibido':
      return Icons.move_to_inbox_rounded;
    case 'en_control':
      return Icons.fact_check_rounded;
    case 'aceptado':
      return Icons.verified_rounded;
    case 'rechazado':
      return Icons.block_rounded;
    case 'cancelado':
      return Icons.cancel_rounded;
    default:
      return Icons.inventory_2_rounded;
  }
}
