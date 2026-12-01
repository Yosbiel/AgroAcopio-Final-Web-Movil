// Constantes de tiempo y límites que usan los servicios y las pantallas.
// Valores generales de la app.
class Config {
  // Cada cuánto se comprueba si el servidor responde.
  static const intervaloConexion = Duration(seconds: 8);

  // Tiempo máximo de espera de una petición normal.
  static const esperaPeticion = Duration(seconds: 8);

  // Tiempo máximo cuando se suben fotos (tardan más).
  static const esperaSubida = Duration(seconds: 40);

  // Máximo de fotos por anuncio.
  static const maxFotos = 3;
}
