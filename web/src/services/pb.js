import PocketBase from 'pocketbase'

// Por defecto usa el mismo host desde el que se abrió el panel, puerto 8090.
export const URL_SERVIDOR =
  import.meta.env.VITE_PB_URL || `http://${window.location.hostname}:8090`

const pb = new PocketBase(URL_SERVIDOR)
pb.autoCancellation(false)

export default pb
