import { useState } from 'react'
import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, crear } from '../services/api'
import { Cargando, Mensaje, Campo, ModalForm } from '../components/ui'
import Select from '../components/Select'
import { useAvisos } from '../components/Avisos'
import { num, fmtDia, fmtFechaHora, fmtKg, hoyUTC } from '../utils/formato'

export default function Despachos() {
  const [punto, setPunto] = useState('')
  const [modal, setModal] = useState(false)

  const { datos, error, cargando } = useDatos(
    async () => {
      const [despachos, lotes, todos, puntos] = await Promise.all([
        listar('despachos', { sort: '-created', expand: 'punto_venta' }),
        listar('v_lotes', { filter: "estado = 'aceptado' && existencia > 0", sort: 'vencimiento' }),
        listar('v_lotes', { fields: 'id,codigo,producto_nombre' }),
        listar('puntos_venta', { sort: 'nombre' }),
      ])
      const info = Object.fromEntries(todos.map((l) => [l.id, l]))
      return { despachos, lotes, info, puntos }
    },
    [],
    ['despachos', 'lotes', 'puntos_venta']
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <Mensaje>{error}</Mensaje>

  const filas = datos.despachos.filter((d) => !punto || d.punto_venta === punto)

  return (
    <>
      <div className="barra">
        <h2>Despachos</h2>
        <button className="primario" onClick={() => setModal(true)} disabled={datos.lotes.length === 0}>
          Registrar despacho
        </button>
      </div>
      <Mensaje>{error}</Mensaje>

      <div className="filtros">
        <Select value={punto} onChange={(e) => setPunto(e.target.value)}>
          <option value="">Todos los puntos de venta</option>
          {datos.puntos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
      </div>

      <table>
        <thead><tr><th>Fecha</th><th>Lote</th><th>Producto</th><th>Punto de venta</th><th>Cantidad</th></tr></thead>
        <tbody>
          {filas.map((d) => {
            const l = datos.info[d.lote]
            return (
              <tr key={d.id}>
                <td>{fmtFechaHora(d.created)}</td>
                <td>{l ? <Link to={`/lotes/${l.id}`}>{l.codigo}</Link> : '—'}</td>
                <td>{l?.producto_nombre || '—'}</td>
                <td><Link to={`/puntos-venta/${d.punto_venta}`}>{d.expand?.punto_venta?.nombre || '—'}</Link></td>
                <td>{fmtKg(d.cantidad)}</td>
              </tr>
            )
          })}
          {filas.length === 0 && <tr><td colSpan="5">No hay despachos.</td></tr>}
        </tbody>
      </table>

      {modal && (
        <FormDespacho lotes={datos.lotes} puntos={datos.puntos} onCerrar={() => setModal(false)} />
      )}
    </>
  )
}

function FormDespacho({ lotes, puntos, onCerrar }) {
  const { avisar } = useAvisos()
  const hoy = hoyUTC()
  const [producto, setProducto] = useState('')
  const [lote, setLote] = useState('')
  const [punto, setPunto] = useState('')
  const [cantidad, setCantidad] = useState('')

  const productos = [...new Map(lotes.map((l) => [l.producto, l.producto_nombre])).entries()]
  const delProducto = lotes.filter((l) => l.producto === producto) // ya vienen ordenados por vencimiento
  const sugerido = delProducto.find((l) => l.vencimiento >= hoy)
  const elegido = lotes.find((l) => l.id === lote)

  function elegirProducto(id) {
    setProducto(id)
    // Se propone el lote que vence primero; si se elige otro, el servidor decide.
    const s = lotes.filter((l) => l.producto === id).find((l) => l.vencimiento >= hoy)
    setLote(s ? s.id : '')
  }

  async function enviar() {
    const c = num(cantidad)
    if (!lote) throw new Error('Seleccione el lote.')
    if (!punto) throw new Error('Seleccione el punto de venta.')
    if (!(c > 0)) throw new Error('La cantidad debe ser mayor que cero.')
    if (c > elegido.existencia + 0.0005) {
      throw new Error(`El lote solo tiene ${fmtKg(elegido.existencia)} de existencia.`)
    }
    await crear('despachos', { lote, punto_venta: punto, cantidad: c })
    avisar('Despacho registrado.')
    onCerrar()
  }

  return (
    <ModalForm titulo="Registrar despacho" onCerrar={onCerrar} onEnviar={enviar} boton="Despachar">
      <Campo etiqueta="Producto">
        <Select value={producto} onChange={(e) => elegirProducto(e.target.value)}>
          <option value="">Seleccione…</option>
          {productos.map(([id, nombre]) => <option key={id} value={id}>{nombre}</option>)}
        </Select>
      </Campo>
      <Campo etiqueta="Lote">
        <Select value={lote} onChange={(e) => setLote(e.target.value)} disabled={!producto}>
          <option value="">Seleccione…</option>
          {delProducto.map((l) => (
            <option key={l.id} value={l.id}>
              {l.codigo} — vence {fmtDia(l.vencimiento)} — {fmtKg(l.existencia)}
              {l.vencimiento < hoy ? ' (vencido)' : l.id === sugerido?.id ? ' (sugerido)' : ''}
            </option>
          ))}
        </Select>
      </Campo>
      <p className="nota">Se despacha primero el lote que vence antes; el servidor rechaza cualquier otro orden y los lotes vencidos.</p>
      <Campo etiqueta="Punto de venta">
        <Select value={punto} onChange={(e) => setPunto(e.target.value)}>
          <option value="">Seleccione…</option>
          {puntos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
      </Campo>
      <Campo etiqueta="Cantidad (kg)">
        <input value={cantidad} inputMode="decimal" maxLength={12} onChange={(e) => setCantidad(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}
