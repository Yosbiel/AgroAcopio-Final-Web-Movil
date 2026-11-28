import { useState } from 'react'
import { Link, useLocation, useParams } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import {
  listar, obtener, filtro, mensajeError,
  recibirLote, pasarAControl, aceptarLote, rechazarLote, cancelarLote,
} from '../services/api'
import { Cargando, Mensaje, Campo, ModalForm, EstadoBadge } from '../components/ui'
import Icono from '../components/Iconos'
import Progreso from '../components/Progreso'
import { useAvisos } from '../components/Avisos'
import { ETIQUETA, FACTOR_CALIDAD, TRANSICIONES, pesoNeto, valorLote } from '../utils/estados'
import { num, fmtDia, fmtFechaHora, fmtKg, fmtDinero } from '../utils/formato'

export default function LoteDetalle() {
  const { id } = useParams()
  const aviso = useLocation().state?.aviso
  const [modal, setModal] = useState(null) // 'recibir' | 'aceptar' | 'rechazar' | null
  const [errAccion, setErrAccion] = useState('')
  const { avisar, confirmar } = useAvisos()

  const { datos, error, cargando, recargar } = useDatos(
    async () => {
      const lote = await obtener('v_lotes', id)
      const [eventos, despachos, producto] = await Promise.all([
        listar('eventos', { filter: filtro('lote = {:id}', { id }), sort: 'created' }),
        listar('despachos', { filter: filtro('lote = {:id}', { id }), sort: 'created', expand: 'punto_venta' }),
        obtener('productos', lote.producto),
      ])
      return { lote, eventos, despachos, producto }
    },
    [id],
    ['lotes', 'despachos'] // cada cambio de etapa actualiza también el historial
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <><Link to="/lotes">← Lotes</Link><Mensaje>{error || 'Lote no encontrado.'}</Mensaje></>

  const { lote, eventos, despachos, producto } = datos
  const siguientes = TRANSICIONES[lote.estado]
  const recibido = !!lote.fecha_recepcion

  async function accion(fn, textoConfirmar, exito) {
    if (textoConfirmar && !(await confirmar(textoConfirmar))) return
    setErrAccion('')
    try {
      await fn()
      await recargar()
      if (exito) avisar(exito)
    } catch (e) {
      setErrAccion(mensajeError(e))
    }
  }

  const cerrarYRecargar = (mensaje) => {
    setModal(null)
    recargar()
    if (mensaje) avisar(mensaje)
  }

  return (
    <>
      <div className="barra">
        <Link to="/lotes" className="volver" aria-label="Volver a lotes"><Icono nombre="atras" /></Link>
        <h2>Lote {lote.codigo} <EstadoBadge estado={lote.estado} /></h2>
        <div className="acciones">
          {siguientes.includes('recibido') && <button className="primario" onClick={() => setModal('recibir')}>Recibir y pesar</button>}
          {siguientes.includes('en_control') && (
            <button className="primario" onClick={() => accion(() => pasarAControl(lote.id), null, 'Lote pasado a control.')}>Pasar a control</button>
          )}
          {siguientes.includes('aceptado') && <button className="primario" onClick={() => setModal('aceptar')}>Aceptar</button>}
          {siguientes.includes('rechazado') && <button onClick={() => setModal('rechazar')}>Rechazar</button>}
          {siguientes.includes('cancelado') && (
            <button onClick={() => accion(() => cancelarLote(lote.id), '¿Cancelar este anuncio? No se puede deshacer.', 'Anuncio cancelado.')}>
              Cancelar anuncio
            </button>
          )}
        </div>
      </div>

      <Mensaje tipo="aviso">{aviso}</Mensaje>
      <Mensaje>{errAccion || error}</Mensaje>

      <Progreso estado={lote.estado} />

      <div className="dos">
        <div>
      <dl className="ficha">
        <dt>Productor</dt><dd>{lote.productor_nombre} ({lote.productor_codigo})</dd>
        <dt>Producto</dt><dd>{lote.producto_nombre}</dd>
        <dt>Cantidad estimada</dt><dd>{fmtKg(lote.cantidad_estimada)}</dd>
        <dt>Fecha prevista</dt><dd>{fmtDia(lote.fecha_prevista)}</dd>
        {recibido && (
          <>
            <dt>Recibido</dt><dd>{fmtFechaHora(lote.fecha_recepcion)}</dd>
            <dt>Peso bruto</dt><dd>{fmtKg(lote.peso_bruto)}</dd>
            <dt>Peso del recipiente</dt><dd>{fmtKg(lote.peso_recipiente)}</dd>
            <dt>Peso neto</dt><dd>{fmtKg(lote.peso_neto)}</dd>
            <dt>Vencimiento</dt><dd>{fmtDia(lote.vencimiento)}</dd>
          </>
        )}
        {lote.estado === 'aceptado' && (
          <>
            <dt>Calidad</dt><dd>{lote.calidad} ({FACTOR_CALIDAD[lote.calidad] * 100} % del precio)</dd>
            <dt>Precio por kg</dt><dd>{fmtDinero(lote.precio_kg)}</dd>
            <dt>Valor</dt><dd>{fmtDinero(lote.valor)}</dd>
            <dt>Despachado</dt><dd>{fmtKg(lote.despachado)}</dd>
            <dt>Existencia</dt><dd>{fmtKg(lote.existencia)}</dd>
          </>
        )}
        {lote.estado === 'rechazado' && <><dt>Motivo del rechazo</dt><dd>{lote.motivo_rechazo}</dd></>}
      </dl>

      {despachos.length > 0 && (
        <>
          <h3>Despachos</h3>
          <table>
            <thead><tr><th>Fecha</th><th>Punto de venta</th><th>Cantidad</th></tr></thead>
            <tbody>
              {despachos.map((d) => (
                <tr key={d.id}>
                  <td>{fmtFechaHora(d.created)}</td>
                  <td>{d.expand?.punto_venta?.nombre || '—'}</td>
                  <td>{fmtKg(d.cantidad)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </>
      )}
        </div>
        <div>
      <h3>Historial</h3>
      <ol className="historial">
        {eventos.map((ev) => (
          <li key={ev.id}>
            <strong>{ETIQUETA[ev.estado_nuevo]}</strong> — {fmtFechaHora(ev.created)}
            {ev.estado_anterior && <small> (desde {ETIQUETA[ev.estado_anterior]})</small>}
          </li>
        ))}
      </ol>
        </div>
      </div>

      {modal === 'recibir' && <ModalRecibir lote={lote} onCerrar={() => setModal(null)} onListo={cerrarYRecargar} />}
      {modal === 'aceptar' && <ModalAceptar lote={lote} producto={producto} onCerrar={() => setModal(null)} onListo={cerrarYRecargar} />}
      {modal === 'rechazar' && <ModalRechazar lote={lote} onCerrar={() => setModal(null)} onListo={cerrarYRecargar} />}
    </>
  )
}

function ModalRecibir({ lote, onCerrar, onListo }) {
  const [bruto, setBruto] = useState('')
  const [recipiente, setRecipiente] = useState('0')
  const b = num(bruto)
  const r = num(recipiente)
  const neto = b > 0 && r >= 0 ? pesoNeto(b, r) : NaN

  async function enviar() {
    if (!(b > 0)) throw new Error('El peso bruto debe ser mayor que cero.')
    if (!(r >= 0)) throw new Error('El peso del recipiente no puede ser negativo.')
    if (r > b) throw new Error('El peso del recipiente no puede ser mayor que el peso bruto.')
    if (!(pesoNeto(b, r) > 0)) throw new Error('El peso neto debe ser mayor que cero.')
    await recibirLote(lote.id, b, r)
    onListo('Lote recibido y pesado.')
  }

  return (
    <ModalForm titulo={`Recibir lote ${lote.codigo}`} onCerrar={onCerrar} onEnviar={enviar} boton="Registrar recepción">
      <p className="nota">Estos pesos quedan fijos una vez registrada la recepción.</p>
      <Campo etiqueta="Peso bruto (kg)">
        <input value={bruto} inputMode="decimal" maxLength={12} onChange={(e) => setBruto(e.target.value)} />
      </Campo>
      <Campo etiqueta="Peso del recipiente (kg)">
        <input value={recipiente} inputMode="decimal" maxLength={12} onChange={(e) => setRecipiente(e.target.value)} />
      </Campo>
      <p>Peso neto: <strong>{Number.isFinite(neto) ? fmtKg(neto) : '—'}</strong></p>
    </ModalForm>
  )
}

function ModalAceptar({ lote, producto, onCerrar, onListo }) {
  const [calidad, setCalidad] = useState('')

  async function enviar() {
    if (!calidad) throw new Error('Seleccione la calidad (A, B o C).')
    await aceptarLote(lote.id, calidad)
    onListo('Lote aceptado.')
  }

  return (
    <ModalForm titulo={`Aceptar lote ${lote.codigo}`} onCerrar={onCerrar} onEnviar={enviar} boton="Aceptar lote">
      <p className="nota">
        El precio por kilo ({fmtDinero(producto.precio_kg)}) se toma del producto al aceptar y queda fijo en el lote.
      </p>
      {['A', 'B', 'C'].map((c) => (
        <label key={c} className="check">
          <input type="radio" name="calidad" checked={calidad === c} onChange={() => setCalidad(c)} />
          Calidad {c} — paga {FACTOR_CALIDAD[c] * 100} %
        </label>
      ))}
      <p>
        Valor del lote:{' '}
        <strong>{calidad ? fmtDinero(valorLote(lote.peso_neto, producto.precio_kg, calidad)) : '—'}</strong>
      </p>
    </ModalForm>
  )
}

function ModalRechazar({ lote, onCerrar, onListo }) {
  const [motivo, setMotivo] = useState('')

  async function enviar() {
    if (!motivo.trim()) throw new Error('Indique el motivo del rechazo.')
    await rechazarLote(lote.id, motivo.trim())
    onListo('Lote rechazado.')
  }

  return (
    <ModalForm titulo={`Rechazar lote ${lote.codigo}`} onCerrar={onCerrar} onEnviar={enviar} boton="Rechazar lote">
      <p className="nota">Un lote rechazado no se paga y no cambia más de etapa.</p>
      <Campo etiqueta="Motivo">
        <textarea rows={3} maxLength={500} value={motivo} onChange={(e) => setMotivo(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}
