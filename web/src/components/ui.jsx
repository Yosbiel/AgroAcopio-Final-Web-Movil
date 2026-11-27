import { useState } from 'react'
import { ETIQUETA } from '../utils/estados'
import { mensajeError } from '../services/api'

export function EstadoBadge({ estado }) {
  return <span className={`badge badge-${estado}`}>{ETIQUETA[estado] || estado}</span>
}

export function Mensaje({ tipo = 'error', children }) {
  if (!children) return null
  return <div className={`mensaje mensaje-${tipo}`}>{children}</div>
}

export function Cargando() {
  return <p>Cargando…</p>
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
