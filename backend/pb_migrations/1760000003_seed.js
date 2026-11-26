// AgroAcopio - Migración 3: datos de prueba. Todas las fechas se calculan a partir de HOY (UTC).
// Se ejecuta ANTES de los triggers (migración 4), por eso puede insertar estados y eventos directamente.
//
// Productores (código -> nombre):  PR-AB0001 Carlos, PR-AB0002 María, PR-AB0003 Luis,
//                                  PR-AB0004 Ana, PR-AB0005 José, PR-AB0006 Rosa (sin lotes)

migrate((app) => {
  const p2 = (n) => String(n).padStart(2, "0")
  // fecha(-6, "09:00") = hace 6 días a las 09:00 UTC, en el formato de PocketBase
  const fecha = (offsetDias, hhmm) => {
    const d = new Date(Date.now() + offsetDias * 86400000)
    const dia = d.getUTCFullYear() + "-" + p2(d.getUTCMonth() + 1) + "-" + p2(d.getUTCDate())
    return dia + " " + (hhmm || "00:00") + ":00.000Z"
  }

  const guardar = (nombreCol, datos) => {
    const r = new Record(app.findCollectionByNameOrId(nombreCol))
    for (const k in datos) r.set(k, datos[k])
    app.save(r)
    return r
  }
  // El campo created es autodate: se fija por SQL para que el historial sea coherente en el tiempo.
  const fijarCreated = (tabla, id, valor) =>
    app.db().newQuery(`UPDATE ${tabla} SET created = {:c} WHERE id = {:id}`).bind({ c: valor, id }).execute()

  // ---------- Productos (4, vidas útiles 3 / 5 / 10 / 30 días) ----------
  const productos = {}
  for (const [nombre, precio, vida] of [
    ["Tomate", 32, 3], // precio vigente 32: los lotes aceptados conservan el 30 con el que se aceptaron
    ["Plátano", 15, 5],
    ["Yuca", 10, 10],
    ["Calabaza", 8, 30],
  ]) {
    productos[nombre] = guardar("productos", { nombre, precio_kg: precio, vida_util_dias: vida })
  }

  // ---------- Puntos de venta (3) ----------
  const pv = [
    guardar("puntos_venta", { nombre: "Mercado Central", direccion: "Calle Real #120" }),
    guardar("puntos_venta", { nombre: "Hotel Costa Verde", direccion: "Carretera a la costa km 4" }),
    guardar("puntos_venta", { nombre: "Tienda Agropecuaria Norte", direccion: "Reparto Norte, calle 8" }),
  ]

  // ---------- Productores (6, el último sin lotes) ----------
  const prod = [
    ["PR-AB0001", "Carlos Rodríguez", "52110001"],
    ["PR-AB0002", "María Gómez", "52110002"],
    ["PR-AB0003", "Luis Fernández", "52110003"],
    ["PR-AB0004", "Ana Pérez", "52110004"],
    ["PR-AB0005", "José Martínez", "52110005"],
    ["PR-AB0006", "Rosa Díaz", "52110006"],
  ].map(([codigo, nombre, telefono]) => guardar("productores", { codigo, nombre, telefono }))

  // ---------- Lotes (12) ----------
  // ruta = [estado, díasAtrás, "HH:MM"] en orden; la recepción es el paso "recibido".
  const lotes = [
    { c: "LT-AB0001", p: 0, prod: "Yuca", est: "aceptado", cant: 200, bruto: 220, rec: 20, cal: "A", precio: 10,
      ruta: [["anunciado", -8, "08:00"], ["recibido", -6, "09:00"], ["en_control", -6, "10:00"], ["aceptado", -6, "11:30"]] },
    { c: "LT-AB0002", p: 1, prod: "Yuca", est: "aceptado", cant: 120, bruto: 130, rec: 10, cal: "B", precio: 10,
      ruta: [["anunciado", -3, "16:00"], ["recibido", -2, "09:30"], ["en_control", -2, "10:30"], ["aceptado", -2, "12:00"]] },
    { c: "LT-AB0003", p: 0, prod: "Tomate", est: "aceptado", cant: 100, bruto: 100, rec: 10, cal: "A", precio: 30, // VENCIDO
      ruta: [["anunciado", -7, "10:00"], ["recibido", -6, "08:30"], ["en_control", -6, "09:30"], ["aceptado", -6, "10:30"]] },
    { c: "LT-AB0004", p: 2, prod: "Tomate", est: "aceptado", cant: 60, bruto: 60, rec: 5, cal: "C", precio: 30,
      ruta: [["anunciado", -2, "17:00"], ["recibido", -1, "08:00"], ["en_control", -1, "09:00"], ["aceptado", -1, "10:00"]] },
    { c: "LT-AB0005", p: 2, prod: "Plátano", est: "aceptado", cant: 300, bruto: 310, rec: 10, cal: "A", precio: 15,
      ruta: [["anunciado", -3, "11:00"], ["recibido", -1, "07:30"], ["en_control", -1, "08:30"], ["aceptado", -1, "09:15"]] },
    { c: "LT-AB0006", p: 3, prod: "Calabaza", est: "aceptado", cant: 200, bruto: 205, rec: 5, cal: "B", precio: 8,
      ruta: [["anunciado", -6, "12:00"], ["recibido", -5, "08:00"], ["en_control", -5, "09:00"], ["aceptado", -5, "10:00"]] },
    { c: "LT-AB0007", p: 1, prod: "Plátano", est: "rechazado", cant: 150, bruto: 150, rec: 10,
      motivo: "Madurez excesiva y daños por golpes",
      ruta: [["anunciado", -4, "09:00"], ["recibido", -3, "09:00"], ["en_control", -3, "10:00"], ["rechazado", -3, "11:00"]] },
    { c: "LT-AB0008", p: 3, prod: "Tomate", est: "en_control", cant: 80, bruto: 80, rec: 8,
      ruta: [["anunciado", -1, "14:00"], ["recibido", 0, "00:30"], ["en_control", 0, "01:00"]] },
    { c: "LT-AB0009", p: 4, prod: "Yuca", est: "recibido", cant: 140, bruto: 140, rec: 15,
      ruta: [["anunciado", -1, "15:00"], ["recibido", 0, "00:45"]] },
    { c: "LT-AB0010", p: 4, prod: "Calabaza", est: "anunciado", cant: 250, prevista: 2,
      ruta: [["anunciado", 0, "00:15"]] },
    { c: "LT-AB0011", p: 1, prod: "Tomate", est: "anunciado", cant: 120, prevista: 1,
      ruta: [["anunciado", -1, "18:00"]] },
    { c: "LT-AB0012", p: 0, prod: "Plátano", est: "cancelado", cant: 100, prevista: 3,
      ruta: [["anunciado", -2, "14:00"], ["cancelado", -1, "09:00"]] },
  ]

  const idLote = {}
  for (const L of lotes) {
    const recibido = L.ruta.find((s) => s[0] === "recibido")
    const primero = L.ruta[0]
    const r = guardar("lotes", {
      codigo: L.c,
      productor: prod[L.p].id,
      producto: productos[L.prod].id,
      estado: L.est,
      cantidad_estimada: L.cant,
      fecha_prevista: fecha(L.prevista !== undefined ? L.prevista : (recibido ? recibido[1] : 0)),
      peso_bruto: L.bruto || 0,
      peso_recipiente: L.rec || 0,
      fecha_recepcion: recibido ? fecha(recibido[1], recibido[2]) : "",
      calidad: L.cal || "",
      precio_kg: L.precio || 0,
      motivo_rechazo: L.motivo || "",
    })
    idLote[L.c] = r.id
    fijarCreated("lotes", r.id, fecha(primero[1], primero[2]))

    // Eventos coherentes con la etapa actual (uno por cada paso de la ruta)
    let anterior = ""
    for (const [estado, dias, hora] of L.ruta) {
      const ev = guardar("eventos", { lote: r.id, estado_anterior: anterior, estado_nuevo: estado })
      fijarCreated("eventos", ev.id, fecha(dias, hora))
      anterior = estado
    }
  }

  // ---------- Despachos (varios puntos de venta; LT-AB0001 y LT-AB0005 parciales, LT-AB0006 agotado) ----------
  for (const [lote, punto, cantidad, dias, hora] of [
    ["LT-AB0001", 0, 80, -5, "09:00"],
    ["LT-AB0001", 1, 40, -4, "10:00"],
    ["LT-AB0005", 2, 100, 0, "01:30"],
    ["LT-AB0006", 0, 120, -4, "11:00"],
    ["LT-AB0006", 1, 80, -3, "11:00"],
  ]) {
    const d = guardar("despachos", { lote: idLote[lote], punto_venta: pv[punto].id, cantidad })
    fijarCreated("despachos", d.id, fecha(dias, hora))
  }

  // ---------- Pagos ----------
  // Ana (AB0004): acreditado 1120 -> paga 1120 => saldo 0
  // Carlos 4700 (paga 2000 => debe 2700), María 840 (paga 300 => debe 540), Luis 5160 (paga 4500 => debe 660)
  for (const [productor, monto, dias, hora] of [
    [3, 600, -3, "15:00"],
    [3, 520, -1, "15:00"],
    [0, 2000, -4, "15:00"],
    [1, 300, -1, "16:00"],
    [2, 4500, -1, "16:30"],
  ]) {
    const g = guardar("pagos", { productor: prod[productor].id, monto })
    fijarCreated("pagos", g.id, fecha(dias, hora))
  }
}, (app) => {
  for (const n of ["eventos", "pagos", "despachos", "lotes", "puntos_venta", "productos", "productores"]) {
    try {
      for (const r of app.findAllRecords(n)) app.delete(r)
    } catch (_) {}
  }
})
