const p2 = (n) => String(n).padStart(2, '0')

// Fecha de hoy (hora local) como YYYY-MM-DD
export function hoyLocal() {
  const d = new Date()
  return `${d.getFullYear()}-${p2(d.getMonth() + 1)}-${p2(d.getDate())}`
}

// Acepta "1,5" o "1.5". Devuelve NaN si no es un número.
export function num(v) {
  const t = String(v ?? '').trim()
  // Solo dígitos con un separador decimal opcional; rechaza "12abc", "1e3", "1.2.3"...
  if (!/^[+-]?(\d+([.,]\d*)?|[.,]\d+)$/.test(t)) return NaN
  const n = parseFloat(t.replace(',', '.'))
  return Number.isFinite(n) ? n : NaN
}

// "2026-12-01 00:00:00.000Z" -> "01/12/2026" (solo la parte de fecha, sin desplazar por zona horaria)
export function fmtDia(s) {
  if (!s) return '—'
  const [a, m, d] = String(s).substring(0, 10).split('-')
  return `${d}/${m}/${a}`
}

export function fmtFechaHora(s) {
  if (!s) return '—'
  return new Date(String(s).replace(' ', 'T')).toLocaleString('es')
}

export const fmtKg = (n) => `${Number(n || 0).toLocaleString('es', { maximumFractionDigits: 3 })} kg`

export const fmtDinero = (n) =>
  Number(n || 0).toLocaleString('es', { minimumFractionDigits: 2, maximumFractionDigits: 2 })

// ---- Fechas en UTC (el servidor calcula vencimientos con la fecha UTC) ----
export const hoyUTC = () => new Date().toISOString().substring(0, 10)

export function sumarDias(dia, n) {
  const d = new Date(`${dia}T00:00:00Z`)
  d.setUTCDate(d.getUTCDate() + n)
  return d.toISOString().substring(0, 10)
}

// Días desde hoy hasta `dia` (negativo si ya pasó)
export function diasHasta(dia) {
  return Math.round((Date.parse(`${dia}T00:00:00Z`) - Date.parse(`${hoyUTC()}T00:00:00Z`)) / 86400000)
}

export function textoVencimiento(venc) {
  if (!venc) return '—'
  const d = diasHasta(venc)
  if (d < 0) return `Vencido hace ${-d} día(s)`
  if (d === 0) return 'Vence hoy'
  return `Vence en ${d} día(s)`
}
