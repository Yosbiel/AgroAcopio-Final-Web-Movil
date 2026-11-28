import { Children, isValidElement, useEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'

// Desplegable propio. Se usa igual que <select>: mismas <option>, mismo value y onChange(e) con e.target.value.
// La lista se dibuja en el <body> para que ninguna ventana la recorte, y se maneja con teclado.
export default function Select({ value, onChange, children, disabled }) {
  const opciones = Children.toArray(children)
    .filter((c) => isValidElement(c))
    .map((c) => ({
      valor: String(c.props.value ?? ''),
      etiqueta: Children.toArray(c.props.children).join(''),
    }))

  const [abierto, setAbierto] = useState(false)
  const [resalta, setResalta] = useState(0)
  const [pos, setPos] = useState(null)
  const boton = useRef(null)
  const lista = useRef(null)

  const actual = opciones.findIndex((o) => o.valor === String(value ?? ''))
  const mostrado = actual >= 0 ? opciones[actual] : opciones[0]

  function abrir() {
    if (disabled || !boton.current) return
    const r = boton.current.getBoundingClientRect()
    const abajo = window.innerHeight - r.bottom - 12
    const arriba = r.top - 12
    const subir = abajo < 180 && arriba > abajo
    setPos({
      left: r.left,
      width: r.width,
      top: subir ? undefined : r.bottom + 6,
      bottom: subir ? window.innerHeight - r.top + 6 : undefined,
      maxHeight: Math.max(120, Math.min(280, subir ? arriba : abajo)),
    })
    setResalta(actual >= 0 ? actual : 0)
    setAbierto(true)
  }

  const cerrar = () => setAbierto(false)

  function elegir(i) {
    const o = opciones[i]
    if (o) onChange({ target: { value: o.valor } })
    setAbierto(false)
    if (boton.current) boton.current.focus()
  }

  useEffect(() => {
    if (!abierto) return undefined
    const fuera = (e) => {
      const dentro = (lista.current && lista.current.contains(e.target)) || (boton.current && boton.current.contains(e.target))
      if (!dentro) setAbierto(false)
    }
    const alMover = (e) => {
      if (lista.current && lista.current.contains(e.target)) return
      setAbierto(false)
    }
    document.addEventListener('mousedown', fuera)
    window.addEventListener('resize', cerrar)
    window.addEventListener('scroll', alMover, true)
    return () => {
      document.removeEventListener('mousedown', fuera)
      window.removeEventListener('resize', cerrar)
      window.removeEventListener('scroll', alMover, true)
    }
  }, [abierto])

  useEffect(() => {
    if (abierto && lista.current && lista.current.children[resalta]) {
      lista.current.children[resalta].scrollIntoView({ block: 'nearest' })
    }
  }, [abierto, resalta])

  function teclas(e) {
    if (disabled) return
    if (!abierto) {
      if (['ArrowDown', 'ArrowUp', 'Enter', ' '].includes(e.key)) {
        e.preventDefault()
        abrir()
      }
      return
    }
    if (e.key === 'ArrowDown') { e.preventDefault(); setResalta((i) => Math.min(opciones.length - 1, i + 1)) }
    else if (e.key === 'ArrowUp') { e.preventDefault(); setResalta((i) => Math.max(0, i - 1)) }
    else if (e.key === 'Home') { e.preventDefault(); setResalta(0) }
    else if (e.key === 'End') { e.preventDefault(); setResalta(opciones.length - 1) }
    else if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); elegir(resalta) }
    else if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); cerrar() }
    else if (e.key === 'Tab') cerrar()
  }

  return (
    <div className={`sel${abierto ? ' abierto' : ''}`}>
      <button
        type="button"
        ref={boton}
        className={`sel-btn${mostrado && mostrado.valor === '' ? ' vacio' : ''}`}
        disabled={disabled}
        aria-haspopup="listbox"
        aria-expanded={abierto}
        onClick={() => (abierto ? cerrar() : abrir())}
        onKeyDown={teclas}
      >
        <span>{mostrado ? mostrado.etiqueta : ''}</span>
        <i className="chev" />
      </button>
      {abierto &&
        createPortal(
          <ul ref={lista} className="sel-lista" role="listbox" style={pos}>
            {opciones.map((o, i) => (
              <li
                key={`${o.valor}-${i}`}
                role="option"
                aria-selected={i === actual}
                className={`${i === resalta ? 'resalta' : ''}${i === actual ? ' elegido' : ''}`}
                onMouseEnter={() => setResalta(i)}
                onMouseDown={(e) => e.preventDefault()}
                onClick={() => elegir(i)}
              >
                {o.etiqueta}
              </li>
            ))}
          </ul>,
          document.body
        )}
    </div>
  )
}
