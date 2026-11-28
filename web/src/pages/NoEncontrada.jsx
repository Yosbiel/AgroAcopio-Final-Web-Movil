import { Link, useLocation } from 'react-router-dom'

export default function NoEncontrada() {
  const { pathname } = useLocation()
  return (
    <div className="error-pag">
      <div className="grande">404</div>
      <h2>Página no encontrada</h2>
      <p className="nota">La dirección <code>{pathname}</code> no existe en el panel.</p>
      <Link to="/" className="btn primario">Volver al resumen</Link>
    </div>
  )
}
