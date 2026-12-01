import 'package:flutter/material.dart';
import 'tema/tokens.dart';
import 'widgets/agro_boton.dart';

// Hoja "Acerca de": datos del proyecto, del autor y del servidor.
const versionApp = '1.0.0';

// Hoja inferior "Acerca de": datos del proyecto y de quien lo desarrolló (igual que en el panel web).
Future<void> mostrarAcercaDe(
  BuildContext context, {
  required bool enLinea,
  required String url,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ContenidoAcercaDe(enLinea: enLinea, url: url),
  );
}

// Contenido de la hoja "Acerca de": descripción del proyecto y datos del servidor.
class _ContenidoAcercaDe extends StatelessWidget {
  final bool enLinea;
  final String url;
  const _ContenidoAcercaDe({required this.enLinea, required this.url});

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Espacio.xl, 0, Espacio.xl, Espacio.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: c.cabecera,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AgroAcopio', style: Theme.of(context).textTheme.titleLarge),
                      Text('App de productores · versión $versionApp',
                          style: TextStyle(fontSize: 12.5, color: c.suave)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.l),
            Text(
              'Plataforma para gestionar un centro de acopio agropecuario: registra cada lote desde '
              'que el productor anuncia su entrega hasta que se despacha, vigila las existencias para '
              'que salga primero lo que vence antes y lleva las cuentas con los productores. Un '
              'servidor central (PocketBase) comparte los datos entre el panel web y esta app móvil.',
              style: TextStyle(fontSize: 13.5, height: 1.5, color: c.tinta),
            ),
            const SizedBox(height: Espacio.l),
            Container(
              padding: const EdgeInsets.all(Espacio.m),
              decoration: BoxDecoration(
                color: c.panel,
                borderRadius: BorderRadius.circular(Radios.grande),
              ),
              child: Column(
                children: [
                  const _Fila('Desarrollado por', 'Yosbiel Alejandro Díaz Cala'),
                  const _Fila('Estudios', '3er año de Ingeniería Informática'),
                  const _Fila('Universidad', 'Universidad Hermanos Saíz Montes de Oca'),
                  const _Fila('Proyecto', 'Prueba final de Programación Web y Programación para Dispositivos Móviles · 2026'),
                  const _Fila('Tecnologías', 'PocketBase · React · Flutter'),
                  _Fila('Servidor', '$url — ${enLinea ? 'en línea' : 'sin conexión'}'),
                ],
              ),
            ),
            const SizedBox(height: Espacio.l),
            AgroBoton(
              texto: 'Cerrar',
              tipo: TipoBoton.secundario,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// Una fila de dos columnas (etiqueta y valor) de la ficha.
class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;
  const _Fila(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 112, child: Text(etiqueta, style: TextStyle(fontSize: 12.5, color: c.suave))),
          Expanded(child: Text(valor, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
