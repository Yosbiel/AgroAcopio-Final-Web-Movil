import pb from './pb'

const TRADUCCIONES = [
  [/Failed to delete record\. Make sure that the record is not part of a required relation reference\.?/i, 'No se puede borrar: tiene registros asociados.'],
  [/Failed to find all relation records with the provided ids\.?/i, 'El registro relacionado no existe.'],
  [/Failed to load the submitted data due to invalid formatting\.?/i, 'Los datos enviados no tienen un formato válido.'],
  [/Something went wrong while processing your request\.?/i, 'Ocurrió un error en el servidor. Inténtelo de nuevo.'],
  [/The requested resource wasn't found\.?/i, 'No se encontró el registro solicitado.'],
  [/Failed to create record\.?/i, 'No se pudo crear el registro.'],
  [/Failed to update record\.?/i, 'No se pudo guardar el cambio.'],
  [/Failed to delete record\.?/i, 'No se pudo borrar el registro.'],
  [/Value must be unique\.?/i, 'Ya existe un registro con ese valor.'],
  [/Cannot be blank\.?/i, 'Este campo es obligatorio.'],
  [/Invalid value format\.?/i, 'El formato no es válido.'],
  [/The length must be no more than (\d+) character\(s\)\.?/i, 'No puede superar los $1 caracteres.'],
  [/The length must be no less than (\d+) character\(s\)\.?/i, 'Debe tener al menos $1 caracteres.'],
  [/Must be no greater than ([\d.]+)\.?/i, 'No puede ser mayor que $1.'],
  [/Must be no less than ([\d.]+)\.?/i, 'No puede ser menor que $1.'],
  [/Cannot exceed (\d+) file\(s\)\.?/i, 'No puede superar los $1 archivos.'],
  [/^Invalid value .*/i, 'Valor no válido.'],
]

const CAMPOS = {
  codigo: 'Código', nombre: 'Nombre', telefono: 'Teléfono', direccion: 'Dirección',
  precio_kg: 'Precio por kg', vida_util_dias: 'Vida útil', productor: 'Productor', producto: 'Producto',
  cantidad_estimada: 'Cantidad estimada', fecha_prevista: 'Fecha prevista', peso_bruto: 'Peso bruto',
  peso_recipiente: 'Peso del recipiente', calidad: 'Calidad', motivo_rechazo: 'Motivo del rechazo',
  estado: 'Etapa', lote: 'Lote', punto_venta: 'Punto de venta', cantidad: 'Cantidad', monto: 'Monto',
}

// Los mensajes propios del servidor ya vienen en español; los de PocketBase se traducen aquí.
function traducir(texto) {
  let t = String(texto)
  for (const [patron, reemplazo] of TRADUCCIONES) t = t.replace(patron, reemplazo)
  return t
}

// Convierte cualquier error (del servidor, de red o de validación local) en un texto legible.
export function mensajeError(err) {
  if (!err) return 'Error desconocido.'
  if (err.status === 0) {
    return 'No se pudo conectar con el servidor. Verifique que PocketBase esté en marcha.'
  }
  const r = err.response || {}
  const campos = r.data
    ? Object.entries(r.data).map(([k, v]) => `${CAMPOS[k] || k}: ${traducir(v && v.message ? v.message : v)}`)
    : []
  const original = r.message || err.message || 'Error inesperado.'
  // "Failed to create/update record" no aporta nada si ya tenemos el detalle por campo.
  if (campos.length && /^Failed to (create|update) record/i.test(original)) return campos.join(' ')
  const base = traducir(original)
  return campos.length ? `${base} ${campos.join(' ')}` : base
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
