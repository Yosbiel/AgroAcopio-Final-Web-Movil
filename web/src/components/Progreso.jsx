import { ETIQUETA } from '../utils/estados'

// Línea de progreso de las etapas de un lote.
export default function Progreso({ estado }) {
  const final = estado === 'rechazado' ? 'rechazado' : 'aceptado'
  const pasos = estado === 'cancelado' ? ['anunciado', 'cancelado'] : ['anunciado', 'recibido', 'en_control', final]
  const actual = pasos.indexOf(estado)

  return (
    <ol className="progreso">
      {pasos.map((p, i) => {
        const clase = i < actual ? 'hecho' : i === actual ? `actual fin-${p}` : ''
        return (
          <li key={p} className={`paso ${clase}`}>
            <span>{i < actual ? '✓' : i + 1}</span>
            {ETIQUETA[p]}
          </li>
        )
      })}
    </ol>
  )
}
