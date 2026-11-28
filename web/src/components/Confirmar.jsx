import { useState } from 'react'

// Ventana de confirmación con el estilo de la app (sustituye a window.confirm).
export default function Confirmar({ titulo, texto, boton = 'Confirmar', onConfirmar, onCerrar }) {
  const [ocupado, setOcupado] = useState(false)

  async function si() {
    setOcupado(true)
    try {
      await onConfirmar()
    } finally {
      onCerrar()
    }
  }

  return (
    <div className="fondo" onClick={onCerrar}>
      <div className="modal" role="alertdialog" aria-modal="true" onClick={(e) => e.stopPropagation()}>
        <h3>{titulo}</h3>
        <p className="nota">{texto}</p>
        <div className="acciones">
          <button type="button" onClick={onCerrar} disabled={ocupado}>No, volver</button>
          <button type="button" className="primario" onClick={si} disabled={ocupado}>
            {ocupado ? 'Procesando…' : boton}
          </button>
        </div>
      </div>
    </div>
  )
}
