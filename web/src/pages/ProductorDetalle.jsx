import { useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, obtener, filtro } from '../services/api'
import { Cargando, Mensaje, EstadoBadge, Contador, FilaVacia } from '../components/ui'
import Icono from '../components/Iconos'
import ModalPago from '../components/ModalPago'
import { fmtDia, fmtFechaHora, fmtKg, fmtDinero } from '../utils/formato'

export default function ProductorDetalle() {
  const { id } = useParams()
  const [pagando, setPagando] = useState(false)

  const { datos, error, cargando } = useDatos(
    async () => {
      const [cuenta, lotes, pagos] = await Promise.all([
        obtener('v_cuentas', id),
        listar('v_lotes', { filter: filtro('productor = {:id}', { id }), sort: '-created' }),
        listar('pagos', { filter: filtro('productor = {:id}', { id }), sort: '-created' }),
      ])
      return { cuenta, lotes, pagos }
    },
    [id],
    ['lotes', 'pagos', 'productores']
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <><Link to="/productores">← Productores</Link><Mensaje>{error || 'Productor no encontrado.'}</Mensaje></>

  const { cuenta, lotes, pagos } = datos

  return (
    <>
      <div className="barra">
        <Link to="/productores" className="volver" aria-label="Volver a productores"><Icono nombre="atras" /></Link>
        <h2>{cuenta.nombre} <small>({cuenta.codigo})</small></h2>
        <button className="primario" onClick={() => setPagando(true)} disabled={!(cuenta.saldo > 0)}>
          Registrar pago
        </button>
      </div>
      <Mensaje>{error}</Mensaje>
      <p>Teléfono: {cuenta.telefono}</p>

      <div className="tarjetas">
        <div className="tarjeta t-verde"><strong><Contador valor={cuenta.acreditado} formato={fmtDinero} /></strong>acreditado</div>
        <div className="tarjeta t-oscuro"><strong><Contador valor={cuenta.pagado} formato={fmtDinero} /></strong>pagado</div>
        <div className="tarjeta t-ambar"><strong><Contador valor={cuenta.saldo} formato={fmtDinero} /></strong>saldo pendiente</div>
      </div>

      <h3>Lotes</h3>
      <table>
        <thead><tr><th>Lote</th><th>Producto</th><th>Etapa</th><th>Neto</th><th>Calidad</th><th>Valor</th><th>Fecha</th></tr></thead>
        <tbody>
          {lotes.map((l) => (
            <tr key={l.id}>
              <td><Link to={`/lotes/${l.id}`}>{l.codigo}</Link></td>
              <td>{l.producto_nombre}</td>
              <td><EstadoBadge estado={l.estado} /></td>
              <td>{l.fecha_recepcion ? fmtKg(l.peso_neto) : '—'}</td>
              <td>{l.calidad || '—'}</td>
              <td>{l.estado === 'aceptado' ? fmtDinero(l.valor) : '—'}</td>
              <td>{fmtDia(l.fecha_recepcion || l.fecha_prevista)}</td>
            </tr>
          ))}
          {lotes.length === 0 && <FilaVacia cols={7} texto="Este productor aún no tiene lotes." />}
        </tbody>
      </table>

      <h3>Pagos</h3>
      <table>
        <thead><tr><th>Fecha</th><th>Monto</th></tr></thead>
        <tbody>
          {pagos.map((p) => <tr key={p.id}><td>{fmtFechaHora(p.created)}</td><td>{fmtDinero(p.monto)}</td></tr>)}
          {pagos.length === 0 && <FilaVacia cols={2} texto="Sin pagos registrados." />}
        </tbody>
      </table>

      {pagando && <ModalPago cuenta={cuenta} onCerrar={() => setPagando(false)} onListo={() => setPagando(false)} />}
    </>
  )
}
