// AgroAcopio - Migración 4: triggers de SQLite.
// Son la última línea de defensa: se ejecutan dentro de la propia escritura, así que son atómicos
// aunque lleguen dos peticiones simultáneas (existencias, saldo, etapas) y aunque alguien se salte
// la interfaz. Los hooks (pb_hooks) dan los mensajes de error claros; estos triggers garantizan.
//
// IMPORTANTE: no edites estas colecciones desde la UI de administración de PocketBase; si PocketBase
// reconstruye una tabla, los triggers se pierden.

migrate((app) => {
  const sql = (q) => app.db().newQuery(q).execute()

  // ---- Historial: los eventos los escribe la base de datos al crear o cambiar de etapa un lote ----
  sql(`CREATE TRIGGER trg_lotes_evento_alta AFTER INSERT ON lotes
BEGIN
  INSERT INTO eventos (id, lote, estado_anterior, estado_nuevo, created)
  VALUES ('r' || lower(hex(randomblob(7))), NEW.id, '', NEW.estado, strftime('%Y-%m-%d %H:%M:%fZ', 'now'));
END`)

  sql(`CREATE TRIGGER trg_lotes_evento_cambio AFTER UPDATE ON lotes
WHEN OLD.estado IS NOT NEW.estado
BEGIN
  INSERT INTO eventos (id, lote, estado_anterior, estado_nuevo, created)
  VALUES ('r' || lower(hex(randomblob(7))), NEW.id, OLD.estado, NEW.estado, strftime('%Y-%m-%d %H:%M:%fZ', 'now'));
END`)

  // ---- Garantía 1 y 6 y 7: solo las transiciones permitidas, y valores/códigos que no cambian ----
  sql(`CREATE TRIGGER trg_lotes_transicion BEFORE UPDATE ON lotes
BEGIN
  SELECT RAISE(ABORT, 'AGRO_TRANSICION: cambio de etapa no permitido')
  WHERE NOT (
       (OLD.estado = 'anunciado' AND NEW.estado IN ('recibido', 'cancelado'))
    OR (OLD.estado = 'recibido'  AND NEW.estado = 'en_control')
    OR (OLD.estado = 'en_control' AND NEW.estado IN ('aceptado', 'rechazado'))
  );
  SELECT RAISE(ABORT, 'AGRO_INMUTABLE: campo que no se puede modificar')
  WHERE NEW.codigo IS NOT OLD.codigo
     OR NEW.productor IS NOT OLD.productor
     OR NEW.producto IS NOT OLD.producto
     OR NEW.cantidad_estimada IS NOT OLD.cantidad_estimada
     OR NEW.fecha_prevista IS NOT OLD.fecha_prevista
     OR (OLD.estado != 'anunciado' AND (
            NEW.peso_bruto IS NOT OLD.peso_bruto
         OR NEW.peso_recipiente IS NOT OLD.peso_recipiente
         OR NEW.fecha_recepcion IS NOT OLD.fecha_recepcion))
     OR (NEW.estado != 'aceptado' AND (
            NEW.calidad IS NOT OLD.calidad
         OR NEW.precio_kg IS NOT OLD.precio_kg))
     OR (NEW.estado != 'rechazado' AND NEW.motivo_rechazo IS NOT OLD.motivo_rechazo);
END`)

  // ---- Garantías 3 y 4: despachos (existencia, lote aceptado, no vencido, primero vence primero) ----
  sql(`CREATE TRIGGER trg_despachos_validar BEFORE INSERT ON despachos
BEGIN
  SELECT RAISE(ABORT, 'AGRO_NO_ACEPTADO: solo se despachan lotes aceptados')
  WHERE (SELECT estado FROM v_lotes WHERE id = NEW.lote) IS NOT 'aceptado';

  SELECT RAISE(ABORT, 'AGRO_EXISTENCIA: no hay existencia suficiente en el lote')
  WHERE NEW.cantidad > (SELECT existencia FROM v_lotes WHERE id = NEW.lote) + 0.0005;

  SELECT RAISE(ABORT, 'AGRO_VENCIDO: el lote esta vencido')
  WHERE (SELECT vencimiento FROM v_lotes WHERE id = NEW.lote) < date('now');

  SELECT RAISE(ABORT, 'AGRO_FEFO: existe un lote del mismo producto que vence antes')
  WHERE EXISTS (
    SELECT 1 FROM v_lotes o, v_lotes t
    WHERE t.id = NEW.lote
      AND o.producto = t.producto
      AND o.estado = 'aceptado'
      AND o.existencia > 0.0005
      AND o.vencimiento < t.vencimiento
      AND o.vencimiento >= date('now')
  );
END`)

  // ---- Garantía 5: un pago nunca supera el saldo pendiente ----
  sql(`CREATE TRIGGER trg_pagos_validar BEFORE INSERT ON pagos
BEGIN
  SELECT RAISE(ABORT, 'AGRO_SALDO: el pago supera el saldo pendiente')
  WHERE NEW.monto > COALESCE((SELECT saldo FROM v_cuentas WHERE id = NEW.productor), 0) + 0.000001;
END`)

  // ---- El historial se conserva siempre: no se borran lotes, despachos, pagos ni eventos ----
  for (const t of ["lotes", "despachos", "pagos", "eventos"]) {
    sql(`CREATE TRIGGER trg_${t}_no_delete BEFORE DELETE ON ${t}
BEGIN
  SELECT RAISE(ABORT, 'AGRO_HISTORIAL: los registros de ${t} no se borran');
END`)
  }
  for (const t of ["despachos", "pagos", "eventos"]) {
    sql(`CREATE TRIGGER trg_${t}_no_update BEFORE UPDATE ON ${t}
BEGIN
  SELECT RAISE(ABORT, 'AGRO_HISTORIAL: los registros de ${t} no se editan');
END`)
  }
}, (app) => {
  const sql = (q) => app.db().newQuery(q).execute()
  for (const n of [
    "trg_lotes_evento_alta", "trg_lotes_evento_cambio", "trg_lotes_transicion",
    "trg_despachos_validar", "trg_pagos_validar",
    "trg_lotes_no_delete", "trg_despachos_no_delete", "trg_pagos_no_delete", "trg_eventos_no_delete",
    "trg_despachos_no_update", "trg_pagos_no_update", "trg_eventos_no_update",
  ]) sql(`DROP TRIGGER IF EXISTS ${n}`)
})
