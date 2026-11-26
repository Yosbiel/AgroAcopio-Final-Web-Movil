// AgroAcopio - Migración 1: colecciones base, reglas de API e índices.
// Las reglas "" = abierto (no hay autenticación). null = solo superusuario (nadie por la API).

migrate((app) => {
  const creado = () => ({ type: "autodate", name: "created", onCreate: true, onUpdate: false })
  const crear = (def) => {
    const c = new Collection(def)
    app.save(c)
    return c
  }

  const productores = crear({
    type: "base",
    name: "productores",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "", // PocketBase bloquea el borrado si hay registros con relación obligatoria
    fields: [
      { type: "text", name: "codigo", required: true, max: 20 },
      { type: "text", name: "nombre", required: true, max: 120 },
      { type: "text", name: "telefono", required: true, pattern: "^\\d{8}$" },
      creado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productores_codigo ON productores (codigo)",
      "CREATE UNIQUE INDEX idx_productores_telefono ON productores (telefono)",
    ],
  })

  const productos = crear({
    type: "base",
    name: "productos",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, max: 80 },
      { type: "number", name: "precio_kg", required: true, min: 0.01 },
      { type: "number", name: "vida_util_dias", required: true, min: 1, onlyInt: true },
      creado(),
    ],
    indexes: ["CREATE UNIQUE INDEX idx_productos_nombre ON productos (nombre)"],
  })

  const puntos = crear({
    type: "base",
    name: "puntos_venta",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, max: 120 },
      { type: "text", name: "direccion", max: 200 },
      creado(),
    ],
    indexes: ["CREATE UNIQUE INDEX idx_puntos_venta_nombre ON puntos_venta (nombre)"],
  })

  const lotes = crear({
    type: "base",
    name: "lotes",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "", // los hooks + triggers solo dejan pasar cambios de etapa válidos
    deleteRule: null, // los lotes no se borran
    fields: [
      { type: "text", name: "codigo", required: true, max: 20 },
      { type: "relation", name: "productor", required: true, collectionId: productores.id, maxSelect: 1, cascadeDelete: false },
      { type: "relation", name: "producto", required: true, collectionId: productos.id, maxSelect: 1, cascadeDelete: false },
      {
        type: "select",
        name: "estado",
        required: true,
        maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"],
      },
      { type: "number", name: "cantidad_estimada", required: true, min: 0.01 },
      { type: "date", name: "fecha_prevista", required: true },
      {
        type: "file",
        name: "fotos",
        maxSelect: 3,
        maxSize: 5242880,
        mimeTypes: ["image/jpeg", "image/png", "image/webp"],
        protected: false,
      },
      { type: "number", name: "peso_bruto", min: 0 },
      { type: "number", name: "peso_recipiente", min: 0 },
      { type: "date", name: "fecha_recepcion" },
      { type: "select", name: "calidad", maxSelect: 1, values: ["A", "B", "C"] },
      { type: "number", name: "precio_kg", min: 0 },
      { type: "text", name: "motivo_rechazo", max: 500 },
      creado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_lotes_codigo ON lotes (codigo)",
      "CREATE INDEX idx_lotes_productor ON lotes (productor)",
      "CREATE INDEX idx_lotes_estado ON lotes (estado)",
    ],
  })

  crear({
    type: "base",
    name: "despachos",
    listRule: "",
    viewRule: "",
    createRule: "", // validado por hook + trigger
    updateRule: null,
    deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, maxSelect: 1, cascadeDelete: false },
      { type: "relation", name: "punto_venta", required: true, collectionId: puntos.id, maxSelect: 1, cascadeDelete: false },
      { type: "number", name: "cantidad", required: true, min: 0.001 },
      creado(),
    ],
    indexes: ["CREATE INDEX idx_despachos_lote ON despachos (lote)"],
  })

  crear({
    type: "base",
    name: "pagos",
    listRule: "",
    viewRule: "",
    createRule: "", // validado por hook + trigger
    updateRule: null,
    deleteRule: null,
    fields: [
      { type: "relation", name: "productor", required: true, collectionId: productores.id, maxSelect: 1, cascadeDelete: false },
      { type: "number", name: "monto", required: true, min: 0.01 },
      creado(),
    ],
    indexes: ["CREATE INDEX idx_pagos_productor ON pagos (productor)"],
  })

  crear({
    type: "base",
    name: "eventos",
    listRule: "",
    viewRule: "",
    createRule: null, // los escribe un trigger de la base de datos
    updateRule: null,
    deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, maxSelect: 1, cascadeDelete: false },
      {
        type: "select",
        name: "estado_anterior",
        maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"],
      },
      {
        type: "select",
        name: "estado_nuevo",
        required: true,
        maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"],
      },
      creado(),
    ],
    indexes: ["CREATE INDEX idx_eventos_lote ON eventos (lote)"],
  })
}, (app) => {
  for (const n of ["eventos", "pagos", "despachos", "lotes", "puntos_venta", "productos", "productores"]) {
    try { app.delete(app.findCollectionByNameOrId(n)) } catch (_) {}
  }
})
