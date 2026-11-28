import { useEffect, useState } from 'react'
import { NavLink, Outlet, useLocation } from 'react-router-dom'
import Icono from './Iconos'
import AcercaDe from './AcercaDe'
import pb from '../services/pb'

const MENU = [
  ['/', 'Resumen', 'resumen'],
  ['/lotes', 'Lotes', 'lotes'],
  ['/inventario', 'Inventario', 'inventario'],
  ['/despachos', 'Despachos', 'despachos'],
  ['/cuentas', 'Cuentas', 'cuentas'],
  ['/productores', 'Productores', 'productores'],
  ['/catalogo', 'Catálogo', 'catalogo'],
]

// Título de la pestaña según la pantalla
function tituloDe(ruta) {
  if (ruta === '/') return 'Resumen'
  if (ruta.startsWith('/lotes/')) return 'Detalle de lote'
  if (ruta.startsWith('/productores/')) return 'Detalle de productor'
  if (ruta.startsWith('/puntos-venta/')) return 'Punto de venta'
  const m = MENU.find(([r]) => r !== '/' && ruta.startsWith(r))
  return m ? m[1] : 'Página no encontrada'
}

export default function Layout() {
  const [oscuro, setOscuro] = useState(() => localStorage.getItem('tema') === 'oscuro')
  const [acerca, setAcerca] = useState(false)
  const [enLinea, setEnLinea] = useState(null) // null = comprobando
  const { pathname } = useLocation()

  useEffect(() => {
    document.documentElement.classList.toggle('dark', oscuro)
    localStorage.setItem('tema', oscuro ? 'oscuro' : 'claro')
  }, [oscuro])

  useEffect(() => {
    document.title = `${tituloDe(pathname)} · AgroAcopio`
  }, [pathname])

  // Indicador "En vivo": comprueba el servidor cada pocos segundos
  useEffect(() => {
    let vivo = true
    const comprobar = async () => {
      try {
        await pb.health.check()
        if (vivo) setEnLinea(true)
      } catch {
        if (vivo) setEnLinea(false)
      }
    }
    comprobar()
    const t = setInterval(comprobar, 8000)
    return () => {
      vivo = false
      clearInterval(t)
    }
  }, [])

  return (
    <div className="app">
      <nav className="menu">
        <div className="marca">
          <div className="logo"><Icono nombre="hoja" /></div>
          <b>Agro<br />Acopio</b>
        </div>
        {MENU.map(([ruta, texto, icono]) => (
          <NavLink key={ruta} to={ruta} end={ruta === '/'} className={({ isActive }) => (isActive ? 'activo' : '')}>
            <Icono nombre={icono} />
            {texto}
          </NavLink>
        ))}
        <button type="button" className="acerca" onClick={() => setAcerca(true)}>
          <Icono nombre="info" />
          Acerca de
        </button>
        <button type="button" className="tg" onClick={() => setOscuro(!oscuro)} aria-pressed={oscuro}>
          Modo oscuro<i />
        </button>
        <div className={`vivo${enLinea === false ? ' caido' : ''}`}>
          <span />
          {enLinea === null ? 'Conectando…' : enLinea ? 'En vivo' : 'Sin conexión'}
        </div>
      </nav>
      <main className="contenido">
        {/* key: cada cambio de pantalla vuelve a ejecutar la animación de entrada */}
        <div className="pagina" key={pathname}>
          <Outlet />
        </div>
      </main>
      {acerca && <AcercaDe enLinea={enLinea} onCerrar={() => setAcerca(false)} />}
    </div>
  )
}
