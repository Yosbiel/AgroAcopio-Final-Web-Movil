import { useState } from 'react'
import { crear } from '../services/api'
import { Campo, ModalForm } from './ui'
import { useAvisos } from './Avisos'
import { num, fmtDinero } from '../utils/formato'

// `cuenta` es una fila de la view v_cuentas (id = id del productor).
export default function ModalPago({ cuenta, onCerrar, onListo }) {
  const { avisar } = useAvisos()
  const [monto, setMonto] = useState('')

  async function enviar() {
    const m = num(monto)
    if (!(m > 0)) throw new Error('El monto debe ser mayor que cero.')
    if (Math.abs(m * 100 - Math.round(m * 100)) > 1e-6) throw new Error('El monto admite como máximo 2 decimales.')
    if (m > cuenta.saldo + 1e-6) throw new Error(`El pago supera el saldo pendiente (${fmtDinero(cuenta.saldo)}).`)
    await crear('pagos', { productor: cuenta.id, monto: m })
    avisar('Pago registrado.')
    onListo()
  }

  return (
    <ModalForm titulo={`Registrar pago a ${cuenta.nombre}`} onCerrar={onCerrar} onEnviar={enviar} boton="Registrar pago">
      <p>Saldo pendiente: <strong>{fmtDinero(cuenta.saldo)}</strong></p>
      <p className="nota">Los pagos no se pueden editar ni borrar una vez registrados.</p>
      <Campo etiqueta="Monto a pagar">
        <input value={monto} inputMode="decimal" maxLength={12} onChange={(e) => setMonto(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}
