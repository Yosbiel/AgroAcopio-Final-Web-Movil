import { useEffect } from 'react'
import Icono from './Iconos'
import { URL_SERVIDOR } from '../services/pb'

export const VERSION_PANEL = '1.0.0'

export default function AcercaDe({ enLinea, onCerrar }) {
  useEffect(() => {
    const tecla = (e) => e.key === 'Escape' && onCerrar()
    window.addEventListener('keydown', tecla)
    return () => window.removeEventListener('keydown', tecla)
  }, [onCerrar])

  return (
    <div className="fondo" onClick={onCerrar}>
      <div className="modal acerca-modal" onClick={(e) => e.stopPropagation()}>
        <div className="acerca-cab">
          <div className="logo"><Icono nombre="hoja" /></div>
          <div>
            <h3>AgroAcopio</h3>
            <small>Panel de administración · versión {VERSION_PANEL}</small>
          </div>
        </div>
        <p>
          Plataforma para gestionar un centro de acopio agropecuario: registra cada lote desde que el
          productor anuncia su entrega hasta que se despacha, vigila las existencias para que salga primero
          lo que vence antes y lleva las cuentas con los productores. Un servidor central (PocketBase)
          comparte los datos entre este panel web y la app móvil de los productores.
        </p>
        <dl className="ficha acerca-ficha">
          <dt>Desarrollado por</dt><dd><strong>Yosbiel Alejandro Díaz Cala</strong></dd>
          <dt>Estudios</dt><dd>3er año de Ingeniería Informática</dd>
          <dt>Universidad</dt><dd>Universidad Hermanos Saíz Montes de Oca</dd>
          <dt>Proyecto</dt><dd>Prueba final de Programación Web y Programación para Dispositivos Móviles · 2026</dd>
          <dt>Tecnologías</dt><dd>PocketBase · React · Flutter</dd>
          <dt>Servidor</dt><dd>{URL_SERVIDOR} — {enLinea === null ? 'comprobando…' : enLinea ? 'en línea' : 'sin conexión'}</dd>
        </dl>
        <div className="acciones">
          <button type="button" className="primario" onClick={onCerrar}>Cerrar</button>
        </div>
      </div>
    </div>
  )
}
