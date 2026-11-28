import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar } from '../services/api'
import { Cargando, Mensaje, Contador, FilaVacia } from '../components/ui'
import { ESTADOS, ETIQUETA, DIAS_ALERTA } from '../utils/estados'
import { fmtDia, fmtKg, fmtDinero, hoyUTC, sumarDias, textoVencimiento, diasHasta } from '../utils/formato'

const CLASE_TARJETA = {
  anunciado: 't-ambar', recibido: 't-verde', en_control: 't-oscuro',
  aceptado: 't-teal', rechazado: 't-rojo', cancelado: 't-gris',
}

export default function Resumen() {
  const { datos, error, cargando } = useDatos(
    async () => {
      const [lotes, inventario, cuentas] = await Promise.all([
        listar('v_lotes'),
        listar('v_inventario', { sort: 'nombre' }),
        listar('v_cuentas'),
      ])
      return { lotes, inventario, cuentas }
    },
    [],
    ['lotes', 'despachos', 'pagos', 'productos', 'productores']
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <Mensaje>{error}</Mensaje>

  const { lotes, inventario, cuentas } = datos
  const porEtapa = Object.fromEntries(ESTADOS.map((e) => [e, 0]))
  lotes.forEach((l) => { porEtapa[l.estado] += 1 })

  const limite = sumarDias(hoyUTC(), DIAS_ALERTA)
  const porVencer = lotes
    .filter((l) => l.estado === 'aceptado' && l.existencia > 0 && l.vencimiento && l.vencimiento <= limite)
    .sort((a, b) => a.vencimiento.localeCompare(b.vencimiento))

  const deuda = Math.round(cuentas.reduce((t, c) => t + c.saldo, 0) * 100) / 100

  return (
    <>
      <h2>Resumen</h2>
      <Mensaje>{error}</Mensaje>

      <h3>Lotes por etapa</h3>
      <div className="tarjetas">
        {ESTADOS.map((e) => (
          <div className={`tarjeta ${CLASE_TARJETA[e]}`} key={e}>
            <strong><Contador valor={porEtapa[e]} /></strong>{ETIQUETA[e]}
          </div>
        ))}
      </div>

      <h3>Deuda total con los productores</h3>
      <div className="tarjetas">
        <div className="tarjeta t-ambar"><strong><Contador valor={deuda} formato={fmtDinero} /></strong>pendiente de pago</div>
      </div>

      <h3>Kilos por producto</h3>
      <table>
        <thead><tr><th>Producto</th><th>Existencia</th><th>Lotes con existencia</th></tr></thead>
        <tbody>
          {inventario.map((p) => (
            <tr key={p.id}><td>{p.nombre}</td><td>{fmtKg(p.existencia)}</td><td>{p.lotes}</td></tr>
          ))}
        </tbody>
      </table>

      <h3>Lotes por vencer (próximos {DIAS_ALERTA} días) y vencidos</h3>
      <table>
        <thead><tr><th>Lote</th><th>Producto</th><th>Existencia</th><th>Vencimiento</th><th></th></tr></thead>
        <tbody>
          {porVencer.map((l) => (
            <tr key={l.id}>
              <td><Link to={`/lotes/${l.id}`}>{l.codigo}</Link></td>
              <td>{l.producto_nombre}</td>
              <td>{fmtKg(l.existencia)}</td>
              <td>{fmtDia(l.vencimiento)}</td>
              <td className={diasHasta(l.vencimiento) < 0 ? 'vencido' : 'por-vencer'}>{textoVencimiento(l.vencimiento)}</td>
            </tr>
          ))}
          {porVencer.length === 0 && <FilaVacia cols={5} texto="No hay lotes por vencer." />}
        </tbody>
      </table>
    </>
  )
}
