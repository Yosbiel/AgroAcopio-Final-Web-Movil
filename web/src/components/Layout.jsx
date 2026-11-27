import { NavLink, Outlet } from 'react-router-dom'

const MENU = [
  ['/lotes', 'Lotes'],
  ['/productores', 'Productores'],
  ['/catalogo', 'Catálogo'],
]

export default function Layout() {
  return (
    <div className="app">
      <nav className="menu">
        <h1>AgroAcopio</h1>
        {MENU.map(([ruta, texto]) => (
          <NavLink key={ruta} to={ruta} className={({ isActive }) => (isActive ? 'activo' : '')}>
            {texto}
          </NavLink>
        ))}
      </nav>
      <main className="contenido">
        <Outlet />
      </main>
    </div>
  )
}
