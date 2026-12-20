# CuentaClara

Aplicación móvil para controlar los pagos y el presupuesto mensual del hogar.

**Integrantes:** Julian Zapata Parra
**Asignatura:** Desarrollo de Aplicaciones Móviles Multiplataforma, 2026
**Alternativa escogida:** A, aplicación de temática propia (finanzas personales)

## Objetivo

En un hogar las facturas llegan en fechas distintas y es fácil olvidar una o gastar más de lo previsto. CuentaClara reúne los pagos en un solo lugar, avisa cuáles están vencidos o vencen hoy y compara lo que suman cada mes con un límite por categoría.

## Funciones

- Registro e inicio de sesión. La sesión se conserva al cerrar la app.
- Inicio con el total por pagar, lo pagado en el mes, los vencidos y los próximos pagos.
- Lista de pagos con búsqueda y filtros por estado.
- Detalle de cada pago: editar, eliminar y marcar como pagado.
- Presupuesto mensual por categoría, con aviso al pasarse del límite.
- Estados de carga, datos vacíos y errores con opción de reintentar.

## Tecnologías

| Parte | Herramientas |
|---|---|
| App | Flutter, Dart, Provider, http, flutter_secure_storage |
| API | Node.js 22, Express 5, JSON Web Token, bcryptjs |
| Datos | PostgreSQL 16 |
| Ejecución | Docker Compose |

## Estructura

```
frontend/lib/
  config/      dirección de la API y tema visual
  models/      Pago, Presupuesto, Usuario
  services/    peticiones HTTP y almacenamiento del token
  providers/   gestión de estado con ChangeNotifier
  screens/     pantallas
  widgets/     componentes reutilizables
  utils/       formato, validadores y avisos
backend/
  db/esquema.sql          tablas
  scripts/preparar_db.js  crea las tablas y los datos de prueba
  src/rutas/              endpoints
  src/controladores/      lógica y consultas SQL
  src/validadores/        validación de los datos recibidos
  src/middleware/         autenticación y manejo de errores
```

## Requisitos

- Flutter 3.47 o superior (Dart 3.13.3)
- Docker Desktop abierto
- Un simulador de iOS, un emulador de Android o Chrome

## Instalación y ejecución

### 1. Backend y base de datos

```bash
cd backend
cp .env.example .env
docker compose up -d --build
```

Esto levanta PostgreSQL y la API, crea las tablas y carga los datos de prueba. Para comprobarlo, abra http://localhost:3000/api/salud; debe responder `{"estado":"ok"}`.

### 2. Aplicación

En otra terminal, con el simulador o emulador abierto:

```bash
cd frontend
flutter pub get
flutter run
```

La app usa `http://localhost:3000/api` en iOS y web, y `http://10.0.2.2:3000/api` en el emulador de Android. En un teléfono físico hay que indicar la IP del computador, con ambos en la misma red:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
```

### Cuenta ficticia de prueba

| Correo | Contraseña |
|---|---|
| demo@cuentaclara.co | Demo1234 |

También se puede crear una cuenta nueva desde la app.

## Variables de entorno

Se definen en `backend/.env`, que no se incluye en la entrega. `.env.example` trae valores de ejemplo que sirven para probar en local.

| Variable | Uso |
|---|---|
| `PORT` | Puerto de la API en el computador |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | Conexión a PostgreSQL |
| `JWT_SECRET` | Clave para firmar los tokens (mínimo 32 caracteres) |
| `JWT_EXPIRA` | Duración de la sesión |

Si cambia `DB_PASSWORD` después del primer arranque, ejecute `docker compose down -v` para recrear la base. Ese comando borra los datos guardados.

## API

Todas las rutas, salvo salud, registro y login, exigen `Authorization: Bearer <token>`.

| Método | Ruta | Acción |
|---|---|---|
| GET | `/api/salud` | Comprueba la API y la base |
| POST | `/api/auth/registro` | Crea una cuenta |
| POST | `/api/auth/login` | Inicia sesión |
| GET | `/api/auth/perfil` | Datos del usuario |
| GET | `/api/pagos` | Lista los pagos |
| POST | `/api/pagos` | Crea un pago |
| PUT | `/api/pagos/:id` | Edita un pago |
| PATCH | `/api/pagos/:id/estado` | Marca como pagado o pendiente |
| DELETE | `/api/pagos/:id` | Elimina un pago |
| GET | `/api/presupuestos?mes=AAAA-MM` | Límite y total por categoría |
| PUT | `/api/presupuestos/:categoria` | Define el límite |

## Verificar la persistencia

```bash
cd backend
docker compose exec db psql -U cuenta_clara -c "SELECT concepto, monto, fecha_vencimiento, pagado FROM pagos;"
```

## Seguridad

- Las contraseñas se guardan como hash con bcrypt.
- Los datos se validan en la app y otra vez en el servidor.
- Las consultas SQL usan parámetros y filtran siempre por el usuario del token.
- El token se guarda en el almacenamiento seguro del sistema (Keychain o Keystore).
- Las credenciales están en variables de entorno.

La conexión local usa HTTP. Para publicar la aplicación se necesitaría HTTPS.

## Pruebas

```bash
cd frontend
flutter test
```

Las del backend necesitan Node.js 20 o superior y la base de datos en marcha:

```bash
cd backend
npm install
npm test
```

## Origen del código y uso de IA

El proyecto continúa la aplicación CuentaClara hecha en clase, que guardaba los pagos en memoria con `setState`. De ella se conservan el modelo `Pago`, el formulario, las funciones de formato y la idea del resumen, con modificaciones. Para la entrega final se añadieron el backend, la base de datos, la autenticación, Provider y las pantallas de login, registro, detalle, presupuesto y perfil.

Se usó Claude (Anthropic) como asistente para generar código, pruebas y documentación.
