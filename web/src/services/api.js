import pb from './pb'

// Convierte cualquier error (del servidor, de red o de validación local) en un texto legible.
export function mensajeError(err) {
  if (!err) return 'Error desconocido.'
  if (err.status === 0) {
    return 'No se pudo conectar con el servidor. Verifique que PocketBase esté en marcha.'
  }
  const r = err.response || {}
  const campos = r.data
    ? Object.entries(r.data).map(([k, v]) => `${k}: ${v && v.message ? v.message : v}`)
    : []
  const base = r.message || err.message || 'Error inesperado.'
  return campos.length ? `${base} ${campos.join('; ')}` : base
}

// ---- Acceso genérico a colecciones y views ----
export const filtro = (raw, params) => pb.filter(raw, params)
export const listar = (nombre, opciones = {}) => pb.collection(nombre).getFullList(opciones)
export const obtener = (nombre, id, opciones = {}) => pb.collection(nombre).getOne(id, opciones)
export const crear = (nombre, datos) => pb.collection(nombre).create(datos)
export const actualizar = (nombre, id, datos) => pb.collection(nombre).update(id, datos)

// ---- Cambios de etapa de un lote (el servidor valida cada uno) ----
export const recibirLote = (id, bruto, recipiente) =>
  actualizar('lotes', id, { estado: 'recibido', peso_bruto: bruto, peso_recipiente: recipiente })
export const pasarAControl = (id) => actualizar('lotes', id, { estado: 'en_control' })
export const aceptarLote = (id, calidad) => actualizar('lotes', id, { estado: 'aceptado', calidad })
export const rechazarLote = (id, motivo) =>
  actualizar('lotes', id, { estado: 'rechazado', motivo_rechazo: motivo })
export const cancelarLote = (id) => actualizar('lotes', id, { estado: 'cancelado' })
