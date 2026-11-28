import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router-dom'
import App from './App.jsx'
import ErrorGeneral from './components/ErrorGeneral.jsx'
import { AvisosProvider } from './components/Avisos.jsx'
import './index.css'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <BrowserRouter>
      <ErrorGeneral>
        <AvisosProvider>
          <App />
        </AvisosProvider>
      </ErrorGeneral>
    </BrowserRouter>
  </StrictMode>
)
