import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, crear, recibirLote, filtro, mensajeError } from '../services/api'
import { Cargando, Mensaje, Campo, ModalForm, EstadoBadge } from '../components/ui'
import Select from '../components/Select'
import { useAvisos } from '../components/Avisos'
import { ESTADOS, ETIQUETA, pesoNeto } from '../utils/estados'
import { hoyLocal, num, fmtDia, fmtKg } from '../utils/formato'

export default function Lotes() {
  const [estado, setEstado] = useState('')
  const [producto, setProducto] = useState('')
  const [productor, setProductor] = useState('')
  const [texto, setTexto] = useState('')
  const [q, setQ] = useState('') // texto con pequeña espera para no consultar en cada tecla
  const [modal, setModal] = useState(false)
  const navigate = useNavigate()
  const { avisar } = useAvisos()

  useEffect(() => {
    const t = setTimeout(() => setQ(texto.trim()), 300)
    return () => clearTimeout(t)
  }, [texto])

  // Productores y productos, para los filtros y el formulario
  const ref = useDatos(
    async () => {
      const [productores, productos] = await Promise.all([
        listar('productores', { sort: 'nombre' }),
        listar('productos', { sort: 'nombre' }),
      ])
      return { productores, productos }
    },
    [],
    ['productores', 'productos']
  )

  const { datos, error, cargando } = useDatos(
    () => {
      const partes = []
      if (estado) partes.push(filtro('estado = {:v}', { v: estado }))
      if (producto) partes.push(filtro('producto = {:v}', { v: producto }))
      if (productor) partes.push(filtro('productor = {:v}', { v: productor }))
      if (q) {
        partes.push(
          filtro(
            '(codigo ~ {:q} || productor_nombre ~ {:q} || productor_codigo ~ {:q} || producto_nombre ~ {:q})',
            { q }
          )
        )
      }
      return listar('v_lotes', { filter: partes.join(' && '), sort: '-created' })
    },
    [estado, producto, productor, q],
    ['lotes', 'despachos']
  )

  const productores = ref.datos?.productores || []
  const productos = ref.datos?.productos || []

  return (
    <>
      <div className="barra">
        <h2>Lotes</h2>
        <button className="primario" onClick={() => setModal(true)} disabled={!ref.datos}>Registrar lote</button>
      </div>
      <Mensaje>{error || ref.error}</Mensaje>

      <div className="filtros">
        <Select value={estado} onChange={(e) => setEstado(e.target.value)}>
          <option value="">Todas las etapas</option>
          {ESTADOS.map((e) => <option key={e} value={e}>{ETIQUETA[e]}</option>)}
        </Select>
        <Select value={producto} onChange={(e) => setProducto(e.target.value)}>
          <option value="">Todos los productos</option>
          {productos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
        <Select value={productor} onChange={(e) => setProductor(e.target.value)}>
          <option value="">Todos los productores</option>
          {productores.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
        <input placeholder="Buscar por código o nombre" value={texto} onChange={(e) => setTexto(e.target.value)} />
      </div>

      {cargando && !datos ? (
        <Cargando />
      ) : (
        <table>
          <thead>
            <tr>
              <th>Lote</th><th>Productor</th><th>Producto</th><th>Etapa</th>
              <th>Cantidad</th><th>Fecha</th><th>Vencimiento</th>
            </tr>
          </thead>
          <tbody>
            {(datos || []).map((l) => {
              const recibido = !!l.fecha_recepcion
              return (
                <tr key={l.id}>
                  <td><Link to={`/lotes/${l.id}`}>{l.codigo}</Link></td>
                  <td>{l.productor_nombre} <small>({l.productor_codigo})</small></td>
                  <td>{l.producto_nombre}</td>
                  <td><EstadoBadge estado={l.estado} /></td>
                  <td>{recibido ? `${fmtKg(l.peso_neto)} netos` : `${fmtKg(l.cantidad_estimada)} est.`}</td>
                  <td>{recibido ? `Recibido ${fmtDia(l.fecha_recepcion)}` : `Prevista ${fmtDia(l.fecha_prevista)}`}</td>
                  <td>{l.vencimiento ? fmtDia(l.vencimiento) : '—'}</td>
                </tr>
              )
            })}
            {datos && datos.length === 0 && <tr><td colSpan="7">No hay lotes con esos filtros.</td></tr>}
          </tbody>
        </table>
      )}

      {modal && (
        <FormLote
          productores={productores}
          productos={productos}
          onCerrar={() => setModal(false)}
          onCreado={(id, aviso) => {
            if (!aviso) avisar('Lote registrado.')
            navigate(`/lotes/${id}`, { state: { aviso } })
          }}
        />
      )}
    </>
  )
}

function FormLote({ productores, productos, onCerrar, onCreado }) {
  const hoy = hoyLocal()
  const [productor, setProductor] = useState('')
  const [producto, setProducto] = useState('')
  const [cantidad, setCantidad] = useState('')
  const [fecha, setFecha] = useState(hoy)
  const [sinAviso, setSinAviso] = useState(false) // llega al centro sin anuncio previo
  const [bruto, setBruto] = useState('')
  const [recipiente, setRecipiente] = useState('0')

  async function enviar() {
    const cant = num(cantidad)
    const b = num(bruto)
    const r = num(recipiente)
    if (!productor) throw new Error('Seleccione el productor.')
    if (!producto) throw new Error('Seleccione el producto.')
    if (!(cant > 0)) throw new Error('La cantidad estimada debe ser mayor que cero.')
    if (!sinAviso && (!fecha || fecha < hoy)) throw new Error('La fecha prevista no puede ser anterior a hoy.')
    if (sinAviso) {
      if (!(b > 0)) throw new Error('El peso bruto debe ser mayor que cero.')
      if (!(r >= 0)) throw new Error('El peso del recipiente no puede ser negativo.')
      if (r > b) throw new Error('El peso del recipiente no puede ser mayor que el peso bruto.')
      if (!(pesoNeto(b, r) > 0)) throw new Error('El peso neto debe ser mayor que cero.')
    }

    const lote = await crear('lotes', {
      productor,
      producto,
      cantidad_estimada: cant,
      fecha_prevista: `${sinAviso ? hoy : fecha} 00:00:00.000Z`,
    })
    if (sinAviso) {
      try {
        await recibirLote(lote.id, b, r)
      } catch (e) {
        onCreado(lote.id, `El lote ${lote.codigo} se creó, pero no se pudo registrar la recepción: ${mensajeError(e)}`)
        return
      }
    }
    onCreado(lote.id, '')
  }

  return (
    <ModalForm titulo="Registrar lote" onCerrar={onCerrar} onEnviar={enviar} boton="Registrar">
      <Campo etiqueta="Productor">
        <Select value={productor} onChange={(e) => setProductor(e.target.value)}>
          <option value="">Seleccione…</option>
          {productores.map((p) => <option key={p.id} value={p.id}>{p.codigo} — {p.nombre}</option>)}
        </Select>
      </Campo>
      <Campo etiqueta="Producto">
        <Select value={producto} onChange={(e) => setProducto(e.target.value)}>
          <option value="">Seleccione…</option>
          {productos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </Select>
      </Campo>
      <Campo etiqueta="Cantidad estimada (kg)">
        <input value={cantidad} inputMode="decimal" maxLength={12} onChange={(e) => setCantidad(e.target.value)} />
      </Campo>
      <label className="check">
        <input type="checkbox" checked={sinAviso} onChange={(e) => setSinAviso(e.target.checked)} />
        Llega ahora, sin aviso previo (registrar también la recepción)
      </label>
      {sinAviso ? (
        <>
          <Campo etiqueta="Peso bruto (kg)">
            <input value={bruto} inputMode="decimal" maxLength={12} onChange={(e) => setBruto(e.target.value)} />
          </Campo>
          <Campo etiqueta="Peso del recipiente (kg)">
            <input value={recipiente} inputMode="decimal" maxLength={12} onChange={(e) => setRecipiente(e.target.value)} />
          </Campo>
        </>
      ) : (
        <Campo etiqueta="Fecha prevista de llegada">
          <input type="date" min={hoy} value={fecha} onChange={(e) => setFecha(e.target.value)} />
        </Campo>
      )}
    </ModalForm>
  )
}
