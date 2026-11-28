import { useEffect, useRef, useState } from 'react'
import { ETIQUETA } from '../utils/estados'
import { mensajeError } from '../services/api'
import useContador from '../hooks/useContador'
import Icono from './Iconos'

// Etiqueta de etapa. Cuando la etapa CAMBIA (por ejemplo por tiempo real) hace un "pop"
// y resalta su fila; al aparecer por primera vez no anima.
export function EstadoBadge({ estado }) {
  const previo = useRef(estado)
  const [cambios, setCambios] = useState(0)

  useEffect(() => {
    if (previo.current !== estado) {
      previo.current = estado
      setCambios((c) => c + 1)
    }
  }, [estado])

  return (
    <span key={cambios} className={`badge badge-${estado}${cambios ? ' badge-pop' : ''}`}>
      {ETIQUETA[estado] || estado}
    </span>
  )
}

export function Mensaje({ tipo = 'error', children }) {
  if (!children) return null
  return <div className={`mensaje mensaje-${tipo}`}>{children}</div>
}

// Esqueleto de carga con efecto de brillo
export function Cargando() {
  return (
    <div className="esqueleto" aria-busy="true" aria-label="Cargando">
      <i /><i /><i /><i />
    </div>
  )
}

// Fila de tabla cuando no hay datos
export function FilaVacia({ cols, texto }) {
  return (
    <tr className="vacia">
      <td colSpan={cols}>
        <Icono nombre="vacio" />
        {texto}
      </td>
    </tr>
  )
}

// Número que cuenta hasta su valor. `formato` recibe el valor intermedio (por defecto, entero).
export function Contador({ valor, formato }) {
  const v = useContador(valor)
  return <>{formato ? formato(v) : Math.round(v)}</>
}

export function Campo({ etiqueta, children }) {
  return (
    <label className="campo">
      <span>{etiqueta}</span>
      {children}
    </label>
  )
}

// Ventana con formulario. `onEnviar` es async: si lanza un error, se muestra dentro de la ventana.
// Las validaciones locales lanzan `new Error('mensaje')`; los errores del servidor se traducen solos.
export function ModalForm({ titulo, onCerrar, onEnviar, boton = 'Guardar', children }) {
  const [error, setError] = useState('')
  const [ocupado, setOcupado] = useState(false)

  async function enviar(e) {
    e.preventDefault()
    setError('')
    setOcupado(true)
    try {
      await onEnviar()
    } catch (err) {
      setError(mensajeError(err))
    }
    setOcupado(false)
  }

  return (
    <div className="fondo" onClick={onCerrar}>
      <form className="modal" onClick={(e) => e.stopPropagation()} onSubmit={enviar}>
        <h3>{titulo}</h3>
        {children}
        <Mensaje>{error}</Mensaje>
        <div className="acciones">
          <button type="button" onClick={onCerrar} disabled={ocupado}>Cerrar</button>
          <button type="submit" className="primario" disabled={ocupado}>
            {ocupado ? 'Procesando…' : boton}
          </button>
        </div>
      </form>
    </div>
  )
}
