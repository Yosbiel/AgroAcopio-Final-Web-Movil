# AgroAcopio

Plataforma para gestionar un centro de acopio agropecuario. Reemplaza la libreta y los papeles sueltos con tres piezas que comparten los mismos datos:

| Pieza | Carpeta | Tecnología | Para quién |
|---|---|---|---|
| Servidor | `backend/` | PocketBase 0.41.1 | Guarda los datos y hace cumplir las reglas del centro |
| Panel de administración | `web/` | React (Vite) | Personal del centro |
| App Android | `mobile/` | Flutter (MVVM) | Productores |

La web y la app **no se comunican entre sí**: ambas hablan solo con el servidor, usando el SDK oficial de PocketBase (JavaScript en la web, Dart en Flutter). No hay autenticación (ver [Limitación de seguridad](#limitación-de-seguridad)).

**Autor:** Yosbiel Alejandro Díaz Cala · 3er año de Ingeniería Informática · Universidad Hermanos Saíz Montes de Oca
**Proyecto:** Prueba final de Programación Web y Programación para Dispositivos Móviles · 2026

## Estructura de carpetas

```
.
├── README.md
├── backend/
│   ├── pb_migrations/   esquema, vistas, datos de prueba y triggers
│   ├── pb_hooks/        reglas del centro (JavaScript de PocketBase)
│   ├── pb_data/         base de datos con los datos de prueba ya cargados
│   └── pocketbase.exe   (se descarga; no se versiona)
├── web/
│   └── src/             components, pages, hooks, services, utils
├── mobile/
│   ├── android/         application id com.yosbielalejandro.agroacopio
│   └── lib/
│       ├── core/        configuración, etapas, formato, errores
│       ├── data/        models, services, repositories
│       └── ui/          vistas y ViewModels por pantalla, tema y widgets
└── docs/capturas/       capturas del proyecto
```

## Versiones y requisitos

- **PocketBase:** 0.41.1 (usado como `pocketbase_0.41.1_windows_amd64`; en otros sistemas, la misma versión para su plataforma).
- **Node.js:** 18 o superior (con npm).
- **Flutter:** `FLUTTER_VERSION` (completar con la salida de `flutter --version`). Android SDK y JDK 17.
- **Application id de la app:** `com.yosbielalejandro.agroacopio`

## Cómo levantar el proyecto desde cero

Se hace en este orden: servidor, panel web y app móvil.

### 1. Servidor (PocketBase)

1. Descargar PocketBase **0.41.1** y colocar el ejecutable dentro de `backend/`.
2. Desde `backend/`:

   ```
   ./pocketbase serve --http=0.0.0.0:8090        (Windows: .\pocketbase.exe serve --http=0.0.0.0:8090)
   ```

3. `pb_data/` ya trae los datos de prueba y las migraciones, y los hooks de `pb_hooks/` se cargan solos. El servidor queda en `http://127.0.0.1:8090`.
4. Opcional: crear un superusuario para el panel interno de PocketBase (`http://127.0.0.1:8090/_/`) con `./pocketbase superuser create correo contraseña`.

> No conviene editar las colecciones desde el panel interno: las reglas de los triggers de SQLite viven en las tablas y podrían perderse si PocketBase las reconstruye.

**Reiniciar los datos de prueba:** detener el servidor, borrar la carpeta `backend/pb_data` y volver a arrancarlo. Las migraciones recrean todo con fechas calculadas a partir de **hoy**.

### 2. Panel web

```
cd web
npm install
npm run dev
```

Abrir `http://localhost:5173`. Por defecto usa el mismo equipo desde el que se abre la página, puerto 8090. Para otra dirección, crear `web/.env` con `VITE_PB_URL=http://IP:8090`.

### 3. App móvil

```
cd mobile
flutter pub get
flutter run
```

Al entrar por primera vez se pide:
- **Código de productor** (por ejemplo `PR-AB0001`).
- **Dirección del servidor**: `http://IP-DEL-EQUIPO:8090`. El teléfono y el equipo deben estar en la misma red. La dirección se guarda y no se vuelve a pedir.

### Generar el APK release

```
cd mobile
flutter build apk --release --split-per-abi
```

Los archivos quedan en `mobile/build/app/outputs/flutter-apk/` (`app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk` y `app-x86_64-release.apk`). Para un único APK universal: `flutter build apk --release`.

## Datos de prueba

Se crean la primera vez que arranca el servidor. Las fechas se calculan a partir de la fecha actual.

- **Productos (4):** Tomate (3 días de vida útil), Plátano (5), Yuca (10), Calabaza (30).
- **Productores (6):** códigos `PR-AB0001` a `PR-AB0006` (Carlos, María, Luis, Ana, José y Rosa). Rosa no tiene lotes; Ana tiene saldo cero; Carlos, María y Luis tienen saldo pendiente.
- **Puntos de venta (3).**
- **Lotes (12):** `LT-AB0001` a `LT-AB0012`, con las seis etapas y las tres calidades.
  - `LT-AB0001` y `LT-AB0002` (Yuca): aceptados con vencimientos distintos, para probar "primero vence, primero sale".
  - `LT-AB0003` (Tomate): aceptado y ya vencido.
  - `LT-AB0001`, `LT-AB0005`: con despachos parciales, a más de un punto de venta.
- **Pagos y eventos:** coherentes con la etapa de cada lote.

## Garantías que da el servidor

Se cumplen aunque alguien se salte las dos interfaces y hable directamente con la API:

1. **Orden del proceso:** un lote solo avanza como indica la tabla de cambios; los estados finales no cambian más.
2. **Historial:** cada cambio de etapa lo escribe el propio servidor con su fecha; nadie puede crear, editar ni borrar eventos por la API.
3. **Existencias:** nunca se despacha más de lo que tiene un lote, aun con dos despachos simultáneos.
4. **Primero vence, primero sale:** no se despacha un lote si hay otro del mismo producto, con existencias y vencimiento anterior, ni uno vencido.
5. **Pagos:** un pago nunca supera el saldo pendiente, aun con dos pagos simultáneos; no se editan ni se borran.
6. **Valores congelados:** pesos al pasar a `recibido`; calidad y precio por kilo al pasar a `aceptado`.
7. **Códigos:** los genera el servidor, son únicos y no se pueden fijar ni cambiar.
8. **Coherencia:** las aplicaciones muestran siempre lo guardado, con actualización en tiempo real.

**Cómo se implementa:** reglas de API de las colecciones (lo que está bloqueado por la API), *hooks* de PocketBase (`pb_hooks/`, con mensajes de error claros y los valores que decide el servidor) y *triggers* de SQLite (`pb_migrations/`, que hacen cumplir las reglas de forma atómica dentro de la propia escritura). Los valores calculados (peso neto, valor, vencimiento, existencia, saldo) no se guardan: salen de las vistas `v_lotes`, `v_inventario` y `v_cuentas`.

## Decisiones de diseño

- El valor de cada lote se redondea a 2 decimales.
- Un lote ya vencido **no bloquea** la regla del que vence primero (si no, impediría despachar el resto de ese producto para siempre).
- Los códigos de productor y de lote son aleatorios, no secuenciales.
- Los vencimientos se calculan con la fecha UTC.
- El peso recibido puede ser mayor o menor que la cantidad estimada: la estimada es solo un anuncio; el pago y el inventario usan el peso neto medido.
- La app funciona sin conexión mostrando el último dato conocido, con un aviso claro, y deshabilita las acciones que necesitan el servidor.
- La app no envía notificaciones push, correos ni mensajes. Si está abierta, muestra avisos internos cuando el centro cambia algo.

## Limitación de seguridad

Como no hay autenticación, el servidor no puede distinguir si una petición viene del panel o de la app. Quien conozca la dirección del servidor y el código de otro productor puede ver sus datos, y una petición hecha a mano puede avanzar un lote como si fuera el personal. El código de productor sirve de comodidad y de barrera mínima, pero no es una medida de seguridad fuerte.

Para cerrarla haría falta **autenticación y roles**: usuarios con contraseña para el personal y para cada productor, y reglas de API que limiten a cada productor a sus propios datos y reserven los cambios de etapa, despachos y pagos al personal del centro.

## Capturas

### Panel web

| | |
|---|---|
| ![Resumen](docs/capturas/web-resumen.png) | ![Lotes](docs/capturas/web-lotes.png) |
| ![Detalle de lote](docs/capturas/web-detalle-lote.png) | ![Inventario](docs/capturas/web-inventario.png) |
| ![Despachos](docs/capturas/web-despachos.png) | ![Cuentas](docs/capturas/web-cuentas.png) |
| ![Productor](docs/capturas/web-productor.png) | ![Tema oscuro](docs/capturas/web-oscuro.png) |

### App móvil

| | | |
|---|---|---|
| ![Entrada](docs/capturas/movil-entrada.png) | ![Lotes](docs/capturas/movil-lotes.png) | ![Detalle](docs/capturas/movil-detalle.png) |
| ![Anunciar](docs/capturas/movil-anunciar.png) | ![Cuenta](docs/capturas/movil-cuenta.png) | ![Precios](docs/capturas/movil-precios.png) |
| ![Aviso en vivo](docs/capturas/movil-aviso.png) | ![Sin conexión](docs/capturas/movil-sin-conexion.png) | ![Tema oscuro](docs/capturas/movil-oscuro.png) |
