// AgroAcopio - utilidades compartidas por los hooks.
// En PocketBase los handlers no comparten variables globales: cada handler hace
//   const u = require(`${__hooks}/utils.js`)
// Fechas en UTC para coincidir con date('now') de los triggers y views.

const ALFABETO = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // sin I, O, 0, 1 para no confundir al leer
const p2 = (n) => String(n).padStart(2, "0")

function hoyLocal() {
  const d = new Date()
  return d.getFullYear() + "-" + p2(d.getMonth() + 1) + "-" + p2(d.getDate())
}

function hoyUTC() {
  return new Date().toISOString().substring(0, 10)
}

// "2026-12-01 13:45:10.123Z" (formato de fecha de PocketBase)
function ahoraUTC() {
  return new Date().toISOString().replace("T", " ")
}

// Código aleatorio único: PR-XXXXXX (productores) o LT-XXXXXX (lotes)
function codigoUnico(coleccion, prefijo) {
  for (let i = 0; i < 20; i++) {
    const codigo = prefijo + $security.randomStringWithAlphabet(6, ALFABETO)
    if ($app.countRecords(coleccion, $dbx.exp("codigo = {:c}", { c: codigo })) === 0) return codigo
  }
  throw new Error("No se pudo generar un código único")
}

// Ejecuta una consulta que debe devolver UNA fila y la guarda en `modelo`.
// Devuelve true si la encontró y false si de verdad no existe.
// Cualquier otro fallo (por ejemplo, la base de datos ocupada un instante) se reintenta;
// si persiste, se anota en el registro del servidor y se avisa con un mensaje honesto.
function consultarUno(consulta, parametros, modelo) {
  let ultimo = ""
  for (let intento = 0; intento < 3; intento++) {
    try {
      $app.db().newQuery(consulta).bind(parametros).one(modelo)
      return true
    } catch (err) {
      const texto = String(err)
      if (texto.indexOf("no rows") !== -1) return false
      ultimo = texto
    }
  }
  $app.logger().error("Fallo al consultar la base de datos", "consulta", consulta, "error", ultimo)
  throw new BadRequestError("No se pudo comprobar el dato en el servidor. Inténtelo de nuevo.")
}

// Mensajes claros para un despacho. El trigger de la BD es el que garantiza atómicamente.
function validarDespacho(d) {
  const cantidad = d.getFloat("cantidad")
  if (!(cantidad > 0)) throw new BadRequestError("La cantidad a despachar debe ser mayor que cero.")

  const lote = new DynamicModel({ id: "", codigo: "", estado: "", producto: "", existencia: 0, vencimiento: "" })
  const hayLote = consultarUno(
    "SELECT id, codigo, estado, producto, existencia, COALESCE(vencimiento, '') AS vencimiento FROM v_lotes WHERE id = {:id}",
    { id: d.getString("lote") },
    lote
  )
  if (!hayLote) throw new BadRequestError("El lote indicado no existe.")

  if (lote.estado !== "aceptado") {
    throw new BadRequestError("Solo se pueden despachar lotes aceptados (el lote " + lote.codigo + " está " + lote.estado + ").")
  }
  if (cantidad > lote.existencia + 0.0005) {
    throw new BadRequestError(
      "Existencia insuficiente: el lote " + lote.codigo + " tiene " + lote.existencia.toFixed(3) +
      " kg y se piden " + cantidad + " kg."
    )
  }
  const hoy = hoyUTC()
  if (lote.vencimiento < hoy) {
    throw new BadRequestError("El lote " + lote.codigo + " está vencido (venció el " + lote.vencimiento + ").")
  }

  // Primero vence, primero sale. Los lotes ya vencidos no bloquean: no se pueden despachar de todos modos.
  const antes = arrayOf(new DynamicModel({ id: "", codigo: "", vencimiento: "" }))
  $app.db()
    .newQuery(
      "SELECT id, codigo, vencimiento FROM v_lotes " +
      "WHERE producto = {:p} AND estado = 'aceptado' AND existencia > 0.0005 " +
      "AND vencimiento < {:v} AND vencimiento >= {:hoy} ORDER BY vencimiento LIMIT 1"
    )
    .bind({ p: lote.producto, v: lote.vencimiento, hoy })
    .all(antes)
  if (antes.length > 0) {
    throw new BadRequestError(
      "Debe despachar primero el lote " + antes[0].codigo + ", que vence antes (" + antes[0].vencimiento + ")."
    )
  }
}

// Mensajes claros para un pago. El trigger de la BD es el que garantiza atómicamente.
function validarPago(p) {
  const monto = p.getFloat("monto")
  if (!(monto > 0)) throw new BadRequestError("El monto del pago debe ser mayor que cero.")
  if (Math.abs(monto * 100 - Math.round(monto * 100)) > 1e-6) {
    throw new BadRequestError("El monto del pago admite como máximo 2 decimales.")
  }

  if (!p.getString("productor")) throw new BadRequestError("Debe indicar el productor.")
  const cuenta = new DynamicModel({ saldo: 0 })
  const hayCuenta = consultarUno(
    "SELECT saldo FROM v_cuentas WHERE id = {:id}",
    { id: p.getString("productor") },
    cuenta
  )
  if (!hayCuenta) throw new BadRequestError("El productor indicado no existe.")

  if (monto > cuenta.saldo + 0.000001) {
    throw new BadRequestError(
      "El pago (" + monto.toFixed(2) + ") supera el saldo pendiente del productor (" + cuenta.saldo.toFixed(2) + ")."
    )
  }
}

module.exports = { hoyLocal, hoyUTC, ahoraUTC, codigoUnico, validarDespacho, validarPago }
