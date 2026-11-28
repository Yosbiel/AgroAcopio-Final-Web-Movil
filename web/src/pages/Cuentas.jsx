import { useState } from 'react'
import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar } from '../services/api'
import { Cargando, Mensaje, Contador } from '../components/ui'
import ModalPago from '../components/ModalPago'
import { fmtDinero } from '../utils/formato'

export default function Cuentas() {
  const [pago, setPago] = useState(null) // cuenta a la que se paga
  const { datos, error, cargando } = useDatos(() => listar('v_cuentas', { sort: 'nombre' }), [], ['lotes', 'pagos', 'productores'])

  if (cargando && !datos) return <Cargando />
  if (!datos) return <Mensaje>{error}</Mensaje>

  const deuda = Math.round(datos.reduce((t, c) => t + c.saldo, 0) * 100) / 100

  return (
    <>
      <h2>Cuentas de los productores</h2>
      <Mensaje>{error}</Mensaje>
      <div className="tarjetas">
        <div className="tarjeta t-ambar"><strong><Contador valor={deuda} formato={fmtDinero} /></strong>deuda total</div>
      </div>
      <table>
        <thead>
          <tr><th>Código</th><th>Productor</th><th>Acreditado</th><th>Pagado</th><th>Saldo pendiente</th><th></th></tr>
        </thead>
        <tbody>
          {datos.map((c) => (
            <tr key={c.id}>
              <td>{c.codigo}</td>
              <td><Link to={`/productores/${c.id}`}>{c.nombre}</Link></td>
              <td>{fmtDinero(c.acreditado)}</td>
              <td>{fmtDinero(c.pagado)}</td>
              <td>{fmtDinero(c.saldo)}</td>
              <td><button onClick={() => setPago(c)} disabled={!(c.saldo > 0)}>Registrar pago</button></td>
            </tr>
          ))}
        </tbody>
      </table>
      {pago && <ModalPago cuenta={pago} onCerrar={() => setPago(null)} onListo={() => setPago(null)} />}
    </>
  )
}
