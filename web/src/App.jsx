import { Navigate, Route, Routes } from 'react-router-dom'
import Layout from './components/Layout.jsx'
import Lotes from './pages/Lotes.jsx'
import LoteDetalle from './pages/LoteDetalle.jsx'
import Productores from './pages/Productores.jsx'
import Catalogo from './pages/Catalogo.jsx'

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Navigate to="/lotes" replace />} />
        <Route path="lotes" element={<Lotes />} />
        <Route path="lotes/:id" element={<LoteDetalle />} />
        <Route path="productores" element={<Productores />} />
        <Route path="catalogo" element={<Catalogo />} />
        <Route path="*" element={<p>Página no encontrada.</p>} />
      </Route>
    </Routes>
  )
}
