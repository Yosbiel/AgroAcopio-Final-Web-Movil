import { Component } from 'react'

// Si algo falla de forma inesperada al dibujar la pantalla, se muestra esto en lugar de dejarla en blanco.
export default class ErrorGeneral extends Component {
  constructor(props) {
    super(props)
    this.state = { error: null }
  }

  static getDerivedStateFromError(error) {
    return { error }
  }

  render() {
    if (!this.state.error) return this.props.children
    return (
      <div className="error-pag">
        <div className="grande">¡Vaya!</div>
        <h2>Algo salió mal</h2>
        <p className="nota">{String(this.state.error.message || this.state.error)}</p>
        <button type="button" className="primario" onClick={() => window.location.assign('/')}>
          Volver al inicio
        </button>
      </div>
    )
  }
}
