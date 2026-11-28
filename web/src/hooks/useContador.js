import { useEffect, useRef, useState } from 'react'

// Devuelve un número que "cuenta" desde su valor anterior hasta `valor`.
// Si el usuario pidió reducir el movimiento, salta directamente al valor final.
export default function useContador(valor, duracion = 900) {
  const [v, setV] = useState(0)
  const actual = useRef(0)

  useEffect(() => {
    const reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    if (reducido) {
      actual.current = valor
      setV(valor)
      return undefined
    }
    const desde = actual.current
    let raf
    let t0
    const paso = (t) => {
      if (t0 === undefined) t0 = t
      const p = Math.min((t - t0) / duracion, 1)
      const suave = 1 - Math.pow(1 - p, 3)
      const ahora = p === 1 ? valor : desde + (valor - desde) * suave
      actual.current = ahora
      setV(ahora)
      if (p < 1) raf = requestAnimationFrame(paso)
    }
    raf = requestAnimationFrame(paso)
    return () => cancelAnimationFrame(raf)
  }, [valor, duracion])

  return v
}
