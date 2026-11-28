import { createContext, useCallback, useContext, useMemo, useRef, useState } from 'react'

// Avisos emergentes y confirmaciones con el estilo de la app.
//   const { avisar, confirmar } = useAvisos()
//   avisar('Pago registrado.')            // aviso breve (tipo 'ok' o 'error')
//   if (await confirmar('¿Seguro?')) ...  // reemplaza a window.confirm
const Contexto = createContext(null)

export const useAvisos = () => useContext(Contexto)

export function AvisosProvider({ children }) {
  const [avisos, setAvisos] = useState([])
  const [dialogo, setDialogo] = useState(null)
  const siguiente = useRef(1)

  const quitar = useCallback((id) => setAvisos((a) => a.filter((x) => x.id !== id)), [])

  const avisar = useCallback(
    (texto, tipo = 'ok') => {
      const id = siguiente.current++
      setAvisos((a) => [...a, { id, texto, tipo }])
      setTimeout(() => quitar(id), 3800)
    },
    [quitar]
  )

  const confirmar = useCallback((texto) => new Promise((resolver) => setDialogo({ texto, resolver })), [])

  const responder = (valor) => {
    if (dialogo) dialogo.resolver(valor)
    setDialogo(null)
  }

  const valor = useMemo(() => ({ avisar, confirmar }), [avisar, confirmar])

  return (
    <Contexto.Provider value={valor}>
      {children}
      <div className="toasts" aria-live="polite">
        {avisos.map((a) => (
          <div key={a.id} className={`toast toast-${a.tipo}`} onClick={() => quitar(a.id)}>
            {a.texto}
          </div>
        ))}
      </div>
      {dialogo && (
        <div className="fondo" onClick={() => responder(false)}>
          <div className="modal" onClick={(e) => e.stopPropagation()}>
            <h3>Confirmar</h3>
            <p>{dialogo.texto}</p>
            <div className="acciones">
              <button type="button" onClick={() => responder(false)}>No</button>
              <button type="button" className="primario" onClick={() => responder(true)}>Sí, continuar</button>
            </div>
          </div>
        </div>
      )}
    </Contexto.Provider>
  )
}
