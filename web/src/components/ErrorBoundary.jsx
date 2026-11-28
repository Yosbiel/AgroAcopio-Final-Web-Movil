import { Component } from 'react'
import Icono from './Iconos'

// Si una pantalla falla de forma inesperada, se muestra esto en lugar de una página en blanco.
export default class ErrorBoundary extends Component {
  state = { error: null }

  static getDerivedStateFromError(error) {
    return { error }
  }

  render() {
    if (!this.state.error) return this.props.children
    return (
      <div className="pantalla-error">
        <div className="vacio-pagina">
          <div className="grande"><Icono nombre="alerta" /></div>
          <h2>Algo salió mal</h2>
          <p className="nota">Ocurrió un error inesperado en el panel. Puede intentar recargar la página.</p>
          <p className="nota"><code>{String(this.state.error.message || this.state.error)}</code></p>
          <button className="primario" onClick={() => window.location.reload()}>Recargar</button>{' '}
          <a className="enlace-boton alt" href="/">Ir al resumen</a>
        </div>
      </div>
    )
  }
}
