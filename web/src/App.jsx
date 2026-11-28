import { Route, Routes } from 'react-router-dom'
import Layout from './components/Layout.jsx'
import Resumen from './pages/Resumen.jsx'
import Lotes from './pages/Lotes.jsx'
import LoteDetalle from './pages/LoteDetalle.jsx'
import Inventario from './pages/Inventario.jsx'
import Despachos from './pages/Despachos.jsx'
import Cuentas from './pages/Cuentas.jsx'
import Productores from './pages/Productores.jsx'
import ProductorDetalle from './pages/ProductorDetalle.jsx'
import Catalogo from './pages/Catalogo.jsx'
import PuntoVentaDetalle from './pages/PuntoVentaDetalle.jsx'
import NoEncontrada from './pages/NoEncontrada.jsx'

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Resumen />} />
        <Route path="lotes" element={<Lotes />} />
        <Route path="lotes/:id" element={<LoteDetalle />} />
        <Route path="inventario" element={<Inventario />} />
        <Route path="despachos" element={<Despachos />} />
        <Route path="cuentas" element={<Cuentas />} />
        <Route path="productores" element={<Productores />} />
        <Route path="productores/:id" element={<ProductorDetalle />} />
        <Route path="catalogo" element={<Catalogo />} />
        <Route path="puntos-venta/:id" element={<PuntoVentaDetalle />} />
        <Route path="*" element={<NoEncontrada />} />
      </Route>
    </Routes>
  )
}
