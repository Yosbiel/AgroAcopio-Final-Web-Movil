import { useState } from 'react'
import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, crear, actualizar } from '../services/api'
import { Cargando, Mensaje, Campo, ModalForm } from '../components/ui'
import { useAvisos } from '../components/Avisos'
import { num, fmtDinero } from '../utils/formato'

export default function Catalogo() {
  const [tab, setTab] = useState('productos')
  return (
    <>
      <h2>Catálogo</h2>
      <div className="tabs">
        <button className={tab === 'productos' ? 'activo' : ''} onClick={() => setTab('productos')}>Productos</button>
        <button className={tab === 'puntos' ? 'activo' : ''} onClick={() => setTab('puntos')}>Puntos de venta</button>
      </div>
      {tab === 'productos' ? <Productos /> : <Puntos />}
    </>
  )
}

function Productos() {
  const [modal, setModal] = useState(null)
  const { datos, error, cargando } = useDatos(() => listar('productos', { sort: 'nombre' }), [], ['productos'])

  return (
    <>
      <div className="barra">
        <p className="nota">Cambiar el precio no afecta a los lotes ya aceptados: conservan el precio con el que se aceptaron.</p>
        <button className="primario" onClick={() => setModal({})}>Nuevo producto</button>
      </div>
      <Mensaje>{error}</Mensaje>
      {cargando && !datos ? (
        <Cargando />
      ) : (
        <table>
          <thead>
            <tr><th>Producto</th><th>Precio vigente por kg</th><th>Vida útil (días)</th><th></th></tr>
          </thead>
          <tbody>
            {(datos || []).map((p) => (
              <tr key={p.id}>
                <td>{p.nombre}</td>
                <td>{fmtDinero(p.precio_kg)}</td>
                <td>{p.vida_util_dias}</td>
                <td><button onClick={() => setModal(p)}>Editar</button></td>
              </tr>
            ))}
            {datos && datos.length === 0 && <tr><td colSpan="4">No hay productos.</td></tr>}
          </tbody>
        </table>
      )}
      {modal && <FormProducto inicial={modal.id ? modal : null} onCerrar={() => setModal(null)} />}
    </>
  )
}

function FormProducto({ inicial, onCerrar }) {
  const { avisar } = useAvisos()
  const [nombre, setNombre] = useState(inicial?.nombre || '')
  const [precio, setPrecio] = useState(inicial ? String(inicial.precio_kg) : '')
  const [vida, setVida] = useState(inicial ? String(inicial.vida_util_dias) : '')

  async function enviar() {
    const p = num(precio)
    const v = num(vida)
    if (!nombre.trim()) throw new Error('El nombre es obligatorio.')
    if (!(p > 0)) throw new Error('El precio por kilo debe ser mayor que cero.')
    if (!Number.isInteger(v) || v < 1) throw new Error('La vida útil debe ser un número entero de días (mínimo 1).')
    const datos = { nombre: nombre.trim(), precio_kg: p, vida_util_dias: v }
    if (inicial) await actualizar('productos', inicial.id, datos)
    else await crear('productos', datos)
    avisar(inicial ? 'Producto actualizado.' : 'Producto creado.')
    onCerrar()
  }

  return (
    <ModalForm titulo={inicial ? 'Editar producto' : 'Nuevo producto'} onCerrar={onCerrar} onEnviar={enviar}>
      <Campo etiqueta="Nombre">
        <input value={nombre} maxLength={80} onChange={(e) => setNombre(e.target.value)} />
      </Campo>
      <Campo etiqueta="Precio por kg">
        <input value={precio} inputMode="decimal" maxLength={12} onChange={(e) => setPrecio(e.target.value)} />
      </Campo>
      <Campo etiqueta="Vida útil (días)">
        <input value={vida} inputMode="numeric" maxLength={4} onChange={(e) => setVida(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}

function Puntos() {
  const [modal, setModal] = useState(null)
  const { datos, error, cargando } = useDatos(() => listar('puntos_venta', { sort: 'nombre' }), [], ['puntos_venta'])

  return (
    <>
      <div className="barra">
        <span />
        <button className="primario" onClick={() => setModal({})}>Nuevo punto de venta</button>
      </div>
      <Mensaje>{error}</Mensaje>
      {cargando && !datos ? (
        <Cargando />
      ) : (
        <table>
          <thead>
            <tr><th>Nombre</th><th>Dirección</th><th></th></tr>
          </thead>
          <tbody>
            {(datos || []).map((p) => (
              <tr key={p.id}>
                <td><Link to={`/puntos-venta/${p.id}`}>{p.nombre}</Link></td>
                <td>{p.direccion || '—'}</td>
                <td><button onClick={() => setModal(p)}>Editar</button></td>
              </tr>
            ))}
            {datos && datos.length === 0 && <tr><td colSpan="3">No hay puntos de venta.</td></tr>}
          </tbody>
        </table>
      )}
      {modal && <FormPunto inicial={modal.id ? modal : null} onCerrar={() => setModal(null)} />}
    </>
  )
}

function FormPunto({ inicial, onCerrar }) {
  const { avisar } = useAvisos()
  const [nombre, setNombre] = useState(inicial?.nombre || '')
  const [direccion, setDireccion] = useState(inicial?.direccion || '')

  async function enviar() {
    if (!nombre.trim()) throw new Error('El nombre es obligatorio.')
    const datos = { nombre: nombre.trim(), direccion: direccion.trim() }
    if (inicial) await actualizar('puntos_venta', inicial.id, datos)
    else await crear('puntos_venta', datos)
    avisar(inicial ? 'Punto de venta actualizado.' : 'Punto de venta creado.')
    onCerrar()
  }

  return (
    <ModalForm titulo={inicial ? 'Editar punto de venta' : 'Nuevo punto de venta'} onCerrar={onCerrar} onEnviar={enviar}>
      <Campo etiqueta="Nombre">
        <input value={nombre} maxLength={120} onChange={(e) => setNombre(e.target.value)} />
      </Campo>
      <Campo etiqueta="Dirección">
        <input value={direccion} maxLength={200} onChange={(e) => setDireccion(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}
