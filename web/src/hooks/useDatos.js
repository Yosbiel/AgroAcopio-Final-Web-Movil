import { useCallback, useEffect, useRef, useState } from 'react'
import pb from '../services/pb'
import { mensajeError } from '../services/api'

// Carga datos con `cargar()` y los vuelve a cargar solos cuando cambia algo en el servidor.
//   cargar:       función async que devuelve los datos
//   deps:         valores que, al cambiar, fuerzan una nueva carga (filtros, id...)
//   colecciones:  colecciones BASE a las que suscribirse (las views no emiten eventos realtime,
//                 así que se escuchan las colecciones de las que dependen)
export default function useDatos(cargar, deps = [], colecciones = []) {
  const [datos, setDatos] = useState(null)
  const [error, setError] = useState('')
  const [cargando, setCargando] = useState(true)
  const fn = useRef(cargar)
  fn.current = cargar
  const contador = useRef(0)

  const recargar = useCallback(async () => {
    const n = ++contador.current // descarta respuestas viejas si llegan desordenadas
    try {
      const r = await fn.current()
      if (n === contador.current) {
        setDatos(r)
        setError('')
      }
    } catch (e) {
      if (n === contador.current) setError(mensajeError(e))
    } finally {
      if (n === contador.current) setCargando(false)
    }
  }, [])

  useEffect(() => {
    setCargando(true)
    recargar()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps)

  useEffect(() => {
    let timer = null
    const programar = () => {
      clearTimeout(timer)
      timer = setTimeout(recargar, 250)
    }
    const subs = colecciones.map((c) => {
      const p = pb.collection(c).subscribe('*', programar)
      p.catch(() => {})
      return p
    })
    return () => {
      clearTimeout(timer)
      subs.forEach((p) => p.then((off) => off()).catch(() => {}))
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [colecciones.join(','), recargar])

  return { datos, error, cargando, recargar }
}
