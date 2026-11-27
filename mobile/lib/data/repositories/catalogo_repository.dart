import '../../core/json.dart';
import '../models/producto.dart';
import '../services/servidor_service.dart';
import 'respaldo.dart';

// Los productos del catálogo con su precio vigente.
class CatalogoRepository {
  final ServidorService _servidor;
  final Respaldo _respaldo;
  CatalogoRepository(this._servidor, this._respaldo);

  Future<Resultado<List<Producto>>> productos() {
    return _respaldo.obtener<List<Producto>>(
      clave: 'productos',
      pedir: () => _servidor.lista('productos', orden: 'nombre'),
      convertir: (d) => listaDe(d, Producto.fromJson),
    );
  }

  // Avisa cuando el centro cambia un precio o agrega un producto.
  Future<void Function()> escuchar(void Function() alCambiar) {
    return _servidor.escuchar('productos', (_) => alCambiar());
  }
}
