// Iconos de trazo simple para el menú y los botones.
const ICONOS = {
  hoja: (<><path d="M5 19c0-8 5-14 14-14 0 9-6 14-14 14z" /><path d="M5 19c3-5 6-8 10-10" /></>),
  resumen: (<><rect x="4" y="4" width="7" height="7" rx="2" /><rect x="13" y="4" width="7" height="7" rx="2" /><rect x="4" y="13" width="7" height="7" rx="2" /><rect x="13" y="13" width="7" height="7" rx="2" /></>),
  lotes: (<><path d="M3 7l9-4 9 4-9 4-9-4z" /><path d="M3 7v10l9 4 9-4V7" /><path d="M12 11v10" /></>),
  inventario: (<><path d="M12 3l9 5-9 5-9-5 9-5z" /><path d="M3 12l9 5 9-5" /><path d="M3 16l9 5 9-5" /></>),
  despachos: (<><path d="M3 6h11v10H3z" /><path d="M14 9h4l3 3v4h-7" /><circle cx="7" cy="18.5" r="1.8" /><circle cx="17" cy="18.5" r="1.8" /></>),
  cuentas: (<><path d="M3 8h15a3 3 0 013 3v7a2 2 0 01-2 2H5a2 2 0 01-2-2z" /><path d="M3 8l12-4v4" /><path d="M16 14h3" /></>),
  productores: (<><circle cx="12" cy="8" r="4" /><path d="M4 21c0-4 4-7 8-7s8 3 8 7" /></>),
  catalogo: (<><path d="M3 12V4h8l10 10-8 8z" /><circle cx="7.5" cy="7.5" r="1.5" /></>),
  atras: <path d="M15 5l-7 7 7 7" />,
  info: (<><circle cx="12" cy="12" r="9" /><path d="M12 11v5" /><path d="M12 8h.01" /></>),
}

export default function Icono({ nombre }) {
  return (
    <svg className="ic" viewBox="0 0 24 24" aria-hidden="true">
      {ICONOS[nombre]}
    </svg>
  )
}
