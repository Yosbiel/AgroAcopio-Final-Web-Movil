import { useState } from 'react'
import { Link } from 'react-router-dom'
import useDatos from '../hooks/useDatos'
import { listar, crear, actualizar } from '../services/api'
import { Cargando, Mensaje, Campo, ModalForm } from '../components/ui'
import { useAvisos } from '../components/Avisos'

export default function Productores() {
  const [busqueda, setBusqueda] = useState('')
  const [modal, setModal] = useState(null) // null | {} (nuevo) | productor (editar)
  const [aviso, setAviso] = useState('')
  const { avisar } = useAvisos()
  const { datos, error, cargando } = useDatos(
    () => listar('productores', { sort: 'nombre' }),
    [],
    ['productores']
  )

  const q = busqueda.trim().toLowerCase()
  const filas = (datos || []).filter(
    (p) =>
      !q ||
      p.nombre.toLowerCase().includes(q) ||
      p.codigo.toLowerCase().includes(q) ||
      p.telefono.includes(q)
  )

  return (
    <>
      <div className="barra">
        <h2>Productores</h2>
        <button className="primario" onClick={() => setModal({})}>Registrar productor</button>
      </div>
      <Mensaje tipo="ok">{aviso}</Mensaje>
      <Mensaje>{error}</Mensaje>
      <input
        placeholder="Buscar por nombre, código o teléfono"
        value={busqueda}
        onChange={(e) => setBusqueda(e.target.value)}
      />
      {cargando && !datos ? (
        <Cargando />
      ) : (
        <table>
          <thead>
            <tr><th>Código</th><th>Nombre</th><th>Teléfono</th><th></th></tr>
          </thead>
          <tbody>
            {filas.map((p) => (
              <tr key={p.id}>
                <td>{p.codigo}</td>
                <td><Link to={`/productores/${p.id}`}>{p.nombre}</Link></td>
                <td>{p.telefono}</td>
                <td><button onClick={() => setModal(p)}>Editar</button></td>
              </tr>
            ))}
            {filas.length === 0 && <tr><td colSpan="4">No hay productores.</td></tr>}
          </tbody>
        </table>
      )}
      {modal && (
        <FormProductor
          inicial={modal.id ? modal : null}
          onCerrar={() => setModal(null)}
          onGuardado={(r, esNuevo) => {
            setModal(null)
            avisar(esNuevo ? `Productor registrado. Su código es ${r.codigo}.` : 'Cambios guardados.')
          }}
        />
      )}
    </>
  )
}

function FormProductor({ inicial, onCerrar, onGuardado }) {
  const [nombre, setNombre] = useState(inicial?.nombre || '')
  const [telefono, setTelefono] = useState(inicial?.telefono || '')

  async function enviar() {
    if (!nombre.trim()) throw new Error('El nombre es obligatorio.')
    if (!/^\d{8}$/.test(telefono)) throw new Error('El teléfono debe tener exactamente 8 dígitos.')
    const datos = { nombre: nombre.trim(), telefono }
    const r = inicial
      ? await actualizar('productores', inicial.id, datos)
      : await crear('productores', datos)
    onGuardado(r, !inicial)
  }

  return (
    <ModalForm
      titulo={inicial ? `Editar productor ${inicial.codigo}` : 'Registrar productor'}
      onCerrar={onCerrar}
      onEnviar={enviar}
    >
      {!inicial && <p className="nota">El código del productor lo asigna el servidor al guardar.</p>}
      <Campo etiqueta="Nombre">
        <input value={nombre} maxLength={120} onChange={(e) => setNombre(e.target.value)} />
      </Campo>
      <Campo etiqueta="Teléfono (8 dígitos)">
        <input value={telefono} maxLength={8} inputMode="numeric" onChange={(e) => setTelefono(e.target.value)} />
      </Campo>
    </ModalForm>
  )
}
