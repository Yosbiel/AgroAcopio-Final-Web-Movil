import { Link, useParams } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, obtener, filtro } from '../services/api'
import { Cargando, Mensaje, Contador, FilaVacia } from '../components/ui'
import Icono from '../components/Iconos'
import { fmtFechaHora, fmtKg } from '../utils/formato'

export default function PuntoVentaDetalle() {
  const { id } = useParams()

  const { datos, error, cargando } = useDatos(
    async () => {
      const [punto, despachos] = await Promise.all([
        obtener('puntos_venta', id),
        listar('despachos', { filter: filtro('punto_venta = {:id}', { id }), sort: '-created', expand: 'lote.producto' }),
      ])
      return { punto, despachos }
    },
    [id],
    ['despachos', 'puntos_venta']
  )

  if (cargando && !datos) return <Cargando />
  if (!datos) return <><Link to="/catalogo">← Catálogo</Link><Mensaje>{error || 'Punto de venta no encontrado.'}</Mensaje></>

  const { punto, despachos } = datos
  const total = despachos.reduce((t, d) => t + d.cantidad, 0)

  return (
    <>
      <div className="barra">
        <Link to="/catalogo" className="volver" aria-label="Volver al catálogo"><Icono nombre="atras" /></Link>
        <h2>{punto.nombre}</h2>
      </div>
      <Mensaje>{error}</Mensaje>
      <p>{punto.direccion || 'Sin dirección registrada.'}</p>
      <div className="tarjetas">
        <div className="tarjeta t-teal"><strong><Contador valor={total} formato={fmtKg} /></strong>despachados en total</div>
      </div>

      <h3>Historial de despachos</h3>
      <table>
        <thead><tr><th>Fecha</th><th>Lote</th><th>Producto</th><th>Cantidad</th></tr></thead>
        <tbody>
          {despachos.map((d) => (
            <tr key={d.id}>
              <td>{fmtFechaHora(d.created)}</td>
              <td>{d.expand?.lote ? <Link to={`/lotes/${d.lote}`}>{d.expand.lote.codigo}</Link> : '—'}</td>
              <td>{d.expand?.lote?.expand?.producto?.nombre || '—'}</td>
              <td>{fmtKg(d.cantidad)}</td>
            </tr>
          ))}
          {despachos.length === 0 && <FilaVacia cols={4} texto="Sin despachos a este punto de venta." />}
        </tbody>
      </table>
    </>
  )
}
