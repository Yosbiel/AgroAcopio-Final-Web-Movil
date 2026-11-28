// Etapas de un lote y cambios permitidos (iguales a los que impone el servidor).
export const ESTADOS = ['anunciado', 'recibido', 'en_control', 'aceptado', 'rechazado', 'cancelado']

export const ETIQUETA = {
  anunciado: 'Anunciado',
  recibido: 'Recibido',
  en_control: 'En control',
  aceptado: 'Aceptado',
  rechazado: 'Rechazado',
  cancelado: 'Cancelado',
}

export const TRANSICIONES = {
  anunciado: ['recibido', 'cancelado'],
  recibido: ['en_control'],
  en_control: ['aceptado', 'rechazado'],
  aceptado: [],
  rechazado: [],
  cancelado: [],
}

export const FACTOR_CALIDAD = { A: 1, B: 0.7, C: 0.4 }

export const pesoNeto = (bruto, recipiente) => Math.round((bruto - recipiente) * 1000) / 1000

export const valorLote = (neto, precioKg, calidad) =>
  Math.round(neto * precioKg * (FACTOR_CALIDAD[calidad] || 0) * 100) / 100

// Un lote aceptado con existencias "está por vencer" si vence dentro de este número de días.
export const DIAS_ALERTA = 3
