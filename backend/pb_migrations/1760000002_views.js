// AgroAcopio - Migración 2: views con los valores que NO se guardan, se calculan.
// Factores de calidad: A = 1.0, B = 0.7, C = 0.4. El valor de un lote se redondea a 2 decimales.
// Nota: PocketBase no emite realtime sobre views; los clientes se suscriben a las colecciones base
// (lotes, pagos, despachos) y vuelven a consultar la view.

migrate((app) => {
  const vista = (name, viewQuery) =>
    app.save(new Collection({ type: "view", name, listRule: "", viewRule: "", viewQuery }))

  // Un registro por lote con peso neto, valor, vencimiento, despachado y existencia.
  vista("v_lotes", `
    SELECT
      l.id AS id,
      l.codigo AS codigo,
      l.productor AS productor,
      pr.codigo AS productor_codigo,
      pr.nombre AS productor_nombre,
      l.producto AS producto,
      p.nombre AS producto_nombre,
      l.estado AS estado,
      l.cantidad_estimada AS cantidad_estimada,
      l.fecha_prevista AS fecha_prevista,
      l.peso_bruto AS peso_bruto,
      l.peso_recipiente AS peso_recipiente,
      l.fecha_recepcion AS fecha_recepcion,
      l.calidad AS calidad,
      l.precio_kg AS precio_kg,
      l.motivo_rechazo AS motivo_rechazo,
      l.created AS created,
      CAST(CASE WHEN l.peso_bruto > 0 THEN ROUND(l.peso_bruto - l.peso_recipiente, 3) ELSE 0 END AS REAL) AS peso_neto,
      CAST(CASE WHEN l.estado = 'aceptado'
        THEN ROUND(ROUND(l.peso_bruto - l.peso_recipiente, 3) * l.precio_kg *
             (CASE l.calidad WHEN 'A' THEN 1.0 WHEN 'B' THEN 0.7 ELSE 0.4 END), 2)
        ELSE 0 END AS REAL) AS valor,
      CAST(
        CASE
          WHEN COALESCE(l.fecha_recepcion, '') <> ''
          THEN date(substr(l.fecha_recepcion, 1, 10), printf('+%d days', COALESCE(p.vida_util_dias, 0)))
          ELSE NULL
        END AS TEXT
      ) AS vencimiento,
      CAST(COALESCE(d.total, 0) AS REAL) AS despachado,
      CAST(CASE WHEN l.estado = 'aceptado'
        THEN ROUND(l.peso_bruto - l.peso_recipiente - COALESCE(d.total, 0), 3)
        ELSE 0 END AS REAL) AS existencia
    FROM lotes l
    JOIN productores pr ON pr.id = l.productor
    JOIN productos p ON p.id = l.producto
    LEFT JOIN (SELECT lote, SUM(cantidad) AS total FROM despachos GROUP BY lote) d ON d.lote = l.id
  `)

  // Existencia total por producto (suma de los lotes aceptados).
  vista("v_inventario", `
    SELECT
      p.id AS id,
      p.nombre AS nombre,
      p.vida_util_dias AS vida_util_dias,
      CAST(COALESCE(SUM(x.existencia), 0) AS REAL) AS existencia,
      CAST(COUNT(x.id) AS INTEGER) AS lotes
    FROM productos p
    LEFT JOIN v_lotes x ON x.producto = p.id AND x.estado = 'aceptado' AND x.existencia > 0
    GROUP BY p.id
  `)

  // Cuenta de cada productor: acreditado, pagado y saldo pendiente.
  vista("v_cuentas", `
    SELECT
      pr.id AS id,
      pr.codigo AS codigo,
      pr.nombre AS nombre,
      pr.telefono AS telefono,
      CAST(ROUND(COALESCE(a.total, 0), 2) AS REAL) AS acreditado,
      CAST(ROUND(COALESCE(g.total, 0), 2) AS REAL) AS pagado,
      CAST(ROUND(ROUND(COALESCE(a.total, 0), 2) - ROUND(COALESCE(g.total, 0), 2), 2) AS REAL) AS saldo
    FROM productores pr
    LEFT JOIN (SELECT productor, SUM(valor) AS total FROM v_lotes GROUP BY productor) a ON a.productor = pr.id
    LEFT JOIN (SELECT productor, SUM(monto) AS total FROM pagos GROUP BY productor) g ON g.productor = pr.id
  `)
}, (app) => {
  for (const n of ["v_cuentas", "v_inventario", "v_lotes"]) {
    try { app.delete(app.findCollectionByNameOrId(n)) } catch (_) {}
  }
})