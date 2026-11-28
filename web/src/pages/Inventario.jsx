import { useState } from 'react'
import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar } from '../services/api'
import { Cargando, Mensaje } from '../components/ui'
import Select from '../components/Select'
import { DIAS_ALERTA } from '../utils/estados'
import { fmtDia, fmtKg, hoyUTC, sumarDias, textoVencimiento, diasHasta } from '../utils/formato'

export default function Inventario() {
  const [producto, setProducto] = useState('')
  const [soloPorVencer, setSoloPorVencer] = useState(false)

  const { datos, error, cargando } = useDatos(
    async () => {
      const [productos, lotes] = await Promise.all([
        listar('v_inventario', { sort: 'nombre' }),
        listar('v_lotes', { filter: "estado = 'aceptado' && existencia > 0", sort: 'producto_nombre,vencimiento' }),
      ])
      return { productos, lotes }
    },
    [],
    ['lotes', 'despachos', 'productos']
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <Mensaje>{error}</Mensaje>

  const hoy = hoyUTC()
  const limite = sumarDias(hoy, DIAS_ALERTA)

  // El lote que toca despachar primero de cada producto: el que vence antes y no está vencido.
  const siguiente = {}
  datos.lotes.forEach((l) => {
    if (l.vencimiento >= hoy && !siguiente[l.producto]) siguiente[l.producto] = l.id
  })

  const lotes = datos.lotes.filter(
    (l) => (!producto || l.producto === producto) && (!soloPorVencer || l.vencimiento <= limite)
  )

  return (
    <>
      <h2>Inventario</h2>
      <Mensaje>{error}</Mensaje>

      <h3>Existencias por producto</h3>
      <table>
        <thead><tr><th>Producto</th><th>Vida útil</th><th>Existencia</th><th>Lotes</th></tr></thead>
        <tbody>
          {datos.productos.map((p) => (
            <tr key={p.id}>
              <td>{p.nombre}</td><td>{p.vida_util_dias} días</td><td>{fmtKg(p.existencia)}</td><td>{p.lotes}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <h3>Lotes en almacén (primero el que vence antes)</h3>
      <div className="filtros">
        <Select value={producto} onChange={(e) => setProducto(e.target.value)}>
          <option value="">Todos los productos</option>
          {datos.productos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
        <label className="check">
          <input type="checkbox" checked={soloPorVencer} onChange={(e) => setSoloPorVencer(e.target.checked)} />
          Solo por vencer o vencidos
        </label>
      </div>
      <table>
        <thead>
          <tr><th>Producto</th><th>Lote</th><th>Productor</th><th>Existencia</th><th>Vencimiento</th><th></th></tr>
        </thead>
        <tbody>
          {lotes.map((l) => (
            <tr key={l.id} className={siguiente[l.producto] === l.id ? 'sugerido' : ''}>
              <td>{l.producto_nombre}</td>
              <td><Link to={`/lotes/${l.id}`}>{l.codigo}</Link></td>
              <td>{l.productor_nombre}</td>
              <td>{fmtKg(l.existencia)}</td>
              <td>{fmtDia(l.vencimiento)}</td>
              <td className={diasHasta(l.vencimiento) < 0 ? 'vencido' : l.vencimiento <= limite ? 'por-vencer' : ''}>
                {textoVencimiento(l.vencimiento)}
                {siguiente[l.producto] === l.id && ' — despachar primero'}
              </td>
            </tr>
          ))}
          {lotes.length === 0 && <tr><td colSpan="6">No hay lotes con existencias.</td></tr>}
        </tbody>
      </table>
    </>
  )
}
