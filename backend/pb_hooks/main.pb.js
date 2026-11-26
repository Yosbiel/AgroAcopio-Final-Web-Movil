// AgroAcopio - hooks de PocketBase (solo se disparan con peticiones a la API).
// Dan los mensajes de error claros y fijan los valores que decide el servidor.
// Los triggers de SQLite (migración 4) garantizan lo mismo de forma atómica.

// ------------------------------------------------------------------ PRODUCTORES
onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/utils.js`)
  // El código lo genera el servidor; se ignora cualquier valor enviado.
  e.record.set("codigo", u.codigoUnico("productores", "PR-"))
  e.next()
}, "productores")

onRecordUpdateRequest((e) => {
  if (e.record.getString("codigo") !== e.record.original().getString("codigo")) {
    throw new BadRequestError("El código del productor no se puede modificar.")
  }
  e.next()
}, "productores")

// ------------------------------------------------------------------ LOTES: alta
onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/utils.js`)
  const r = e.record

  if (!(r.getFloat("cantidad_estimada") > 0)) {
    throw new BadRequestError("La cantidad estimada debe ser mayor que cero.")
  }
  const prevista = r.getString("fecha_prevista")
  if (!prevista) throw new BadRequestError("Debe indicar la fecha prevista de llegada.")
  if (prevista.substring(0, 10) < u.hoyLocal()) {
    throw new BadRequestError("La fecha prevista no puede ser anterior a hoy.")
  }

  // Un lote siempre nace en "anunciado", sin pesaje, calidad, precio ni motivo, y con código del servidor.
  r.set("estado", "anunciado")
  r.set("peso_bruto", 0)
  r.set("peso_recipiente", 0)
  r.set("fecha_recepcion", "")
  r.set("calidad", "")
  r.set("precio_kg", 0)
  r.set("motivo_rechazo", "")
  r.set("codigo", u.codigoUnico("lotes", "LT-"))
  e.next()
}, "lotes")

// ------------------------------------------------------------------ LOTES: cambio de etapa
onRecordUpdateRequest((e) => {
  const u = require(`${__hooks}/utils.js`)
  const nuevo = e.record
  const ant = e.record.original()
  const de = ant.getString("estado")
  const a = nuevo.getString("estado")

  const validas = {
    anunciado: ["recibido", "cancelado"],
    recibido: ["en_control"],
    en_control: ["aceptado", "rechazado"],
  }
  if (de === a) {
    throw new BadRequestError("Un lote solo admite cambios de etapa; no se pueden editar sus datos.")
  }
  if (!(validas[de] || []).includes(a)) {
    throw new BadRequestError("Cambio de etapa no permitido: " + de + " → " + a + ".")
  }

  // Solo pueden cambiar los campos propios de cada transición; el resto debe quedar igual.
  const permitidos = {
    recibido: ["peso_bruto", "peso_recipiente", "fecha_recepcion"],
    aceptado: ["calidad", "precio_kg"],
    rechazado: ["motivo_rechazo"],
  }[a] || []
  const textos = ["codigo", "productor", "producto", "fecha_prevista", "fecha_recepcion", "calidad", "motivo_rechazo"]
  const numeros = ["cantidad_estimada", "peso_bruto", "peso_recipiente", "precio_kg"]
  for (const f of textos) {
    if (!permitidos.includes(f) && nuevo.getString(f) !== ant.getString(f)) {
      throw new BadRequestError("El campo «" + f + "» no se puede modificar en este cambio de etapa.")
    }
  }
  for (const f of numeros) {
    if (!permitidos.includes(f) && nuevo.getFloat(f) !== ant.getFloat(f)) {
      throw new BadRequestError("El campo «" + f + "» no se puede modificar en este cambio de etapa.")
    }
  }
  if (
    nuevo.getUnsavedFiles("fotos").length > 0 ||
    JSON.stringify(nuevo.getStringSlice("fotos")) !== JSON.stringify(ant.getStringSlice("fotos"))
  ) {
    throw new BadRequestError("Las fotos del lote no se pueden modificar.")
  }

  if (a === "recibido") {
    const bruto = nuevo.getFloat("peso_bruto")
    const recipiente = nuevo.getFloat("peso_recipiente")
    if (!(bruto > 0)) throw new BadRequestError("El peso bruto debe ser mayor que cero.")
    if (recipiente < 0) throw new BadRequestError("El peso del recipiente no puede ser negativo.")
    if (recipiente > bruto) throw new BadRequestError("El peso del recipiente no puede ser mayor que el peso bruto.")
    if (!(bruto - recipiente > 0)) throw new BadRequestError("El peso neto debe ser mayor que cero.")
    nuevo.set("fecha_recepcion", u.ahoraUTC()) // la fecha de recepción la pone el servidor
  }

  if (a === "aceptado") {
    if (!["A", "B", "C"].includes(nuevo.getString("calidad"))) {
      throw new BadRequestError("Debe asignar una calidad (A, B o C) para aceptar el lote.")
    }
    // El precio por kilo lo toma el servidor del producto en este momento y queda congelado.
    const producto = $app.findRecordById("productos", nuevo.getString("producto"))
    nuevo.set("precio_kg", producto.getFloat("precio_kg"))
  }

  if (a === "rechazado") {
    if (nuevo.getString("motivo_rechazo").trim() === "") {
      throw new BadRequestError("Debe indicar el motivo del rechazo.")
    }
  }

  try {
    e.next()
  } catch (err) {
    // Si otra petición cambió el lote antes, explicarlo claramente.
    const actual = $app.findRecordById("lotes", nuevo.id).getString("estado")
    if (actual !== de) {
      throw new BadRequestError("El lote ya cambió a la etapa «" + actual + "». Recargue e inténtelo de nuevo.")
    }
    throw err
  }
}, "lotes")

// ------------------------------------------------------------------ DESPACHOS
onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/utils.js`)
  u.validarDespacho(e.record)
  try {
    e.next()
  } catch (err) {
    // Si falló por una carrera con otro despacho simultáneo, ahora la validación da el mensaje claro.
    u.validarDespacho(e.record)
    throw err
  }
}, "despachos")

// ------------------------------------------------------------------ PAGOS
onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/utils.js`)
  u.validarPago(e.record)
  try {
    e.next()
  } catch (err) {
    u.validarPago(e.record)
    throw err
  }
}, "pagos")
