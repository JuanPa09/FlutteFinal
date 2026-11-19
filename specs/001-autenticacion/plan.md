# Plan 001 — Autenticación y registro

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-11-19)

## 1. Resumen técnico
Es la primera feature con código, así que también **crea los dos proyectos** (`apps/backend` en NestJS y `apps/mobile`
en Flutter) y el entorno local (Postgres en Docker).

El backend expone `/auth/*` con dos tokens:
- **Access token:** JWT de vida corta.
- **Refresh token:** valor opaco y rotativo, guardado como hash, con vencimiento deslizante de 30 días. Así se cumple "30 días sin uso".

La app guarda los tokens en almacenamiento seguro. Un interceptor HTTP renueva el access token cuando vence y
`go_router` redirige según el estado de sesión y el rol.

## 2. Verificación contra la constitución
- [x] Capas por feature en Flutter (`features/auth/{data,domain,presentation}`); los validadores de dominio son Dart puro (§4)
- [x] Navegación con `go_router` y guards por rol (§4); tokens en `flutter_secure_storage` (§4)
- [x] Módulo `auth` en NestJS, DTOs con `class-validator`, guards por rol en el servidor (§5)
- [x] Secretos (JWT, DB) solo en `.env`; se versiona `.env.example` (§5)
- [x] Esta feature no usa LLM ni MCP (§6 no aplica)

## 3. Estructura que se crea

```
/
├── .gitignore
├── docker-compose.yml            ← postgres:16 (puerto 5432, volumen persistente)
├── README.md                     ← cómo levantar todo en local
└── apps/
    ├── backend/                  ← nest new (TypeScript strict)
    │   ├── prisma/schema.prisma
    │   ├── .env.example
    │   └── src/
    │       ├── main.ts           ← ValidationPipe global, filtro de errores, CORS
    │       ├── core/
    │       │   ├── prisma/       ← PrismaService (módulo global)
    │       │   ├── config/       ← validación de variables de entorno
    │       │   └── errors/       ← AppException + filtro → formato de error (§5.3)
    │       └── auth/
    │           ├── auth.module.ts
    │           ├── auth.controller.ts
    │           ├── auth.service.ts          ← registro, login, bloqueo
    │           ├── token.service.ts         ← emisión/rotación/revocación de tokens
    │           ├── password-hasher.ts       ← argon2id
    │           ├── users.repository.ts
    │           ├── dto/                     ← register.dto, login.dto, refresh.dto
    │           ├── guards/                  ← jwt-auth.guard, roles.guard
    │           └── decorators/              ← @Roles(), @CurrentUser(), @Public()
    └── mobile/                   ← flutter create --org com.docagents --platforms android,ios
        └── lib/
            ├── main.dart
            ├── app.dart                     ← MaterialApp.router + tema
            ├── core/
            │   ├── config/env.dart          ← API_BASE_URL vía --dart-define
            │   ├── network/                 ← cliente dio + AuthInterceptor
            │   ├── storage/                 ← SecureSessionStorage
            │   ├── errors/failure.dart      ← sealed class Failure
            │   ├── router/app_router.dart   ← rutas + redirect por sesión/rol
            │   └── widgets/                 ← PasswordField, LoadingButton
            └── features/
                ├── auth/
                │   ├── domain/   entities/ (User, Role), repositories/auth_repository.dart,
                │   │             usecases/ (register, login, logout, restore_session),
                │   │             validators/auth_validators.dart
                │   ├── data/     datasources/auth_remote_data_source.dart,
                │   │             models/ (user_dto, auth_response_dto),
                │   │             repositories/auth_repository_impl.dart
                │   └── presentation/  controllers/ (session_controller, login_controller,
                │                      register_controller), screens/ (splash, login, register)
                ├── admin_home/presentation/admin_home_screen.dart        ← RN-1.9
                └── consumer_home/presentation/consumer_home_screen.dart  ← RN-1.9
```

## 4. Modelo de datos (Prisma)

```prisma
enum Role {
  ADMIN
  CONSUMER
}

model User {
  id                  String         @id @default(uuid())
  email               String         @unique          // siempre en minúsculas (RN-1.1)
  passwordHash        String                           // argon2id (RN-1.7)
  fullName            String
  role                Role                             // inmutable (RN-1.5)
  businessName        String?                          // obligatorio si role = ADMIN (CA-2)
  failedLoginAttempts Int            @default(0)       // CA-9
  lockedUntil         DateTime?                        // CA-9
  createdAt           DateTime       @default(now())
  updatedAt           DateTime       @updatedAt
  refreshTokens       RefreshToken[]
}

model RefreshToken {
  id         String    @id @default(uuid())
  userId     String
  user       User      @relation(fields: [userId], references: [id], onDelete: Cascade)
  tokenHash  String    @unique                         // SHA-256 del token; el token plano nunca se guarda
  expiresAt  DateTime                                  // ahora + 30 días en cada rotación (RN-1.6)
  revokedAt  DateTime?
  createdAt  DateTime  @default(now())

  @@index([userId])
}
```

## 5. API (backend)

### 5.1 Endpoints

| Método | Ruta | Auth | Body → Respuesta | Errores | CA |
|---|---|---|---|---|---|
| POST | `/auth/register` | Pública | `{fullName, email, password, role, businessName?}` → **201** `AuthResponse` | 400 `VALIDATION_ERROR`, 409 `EMAIL_TAKEN` | 1–5 |
| POST | `/auth/login` | Pública | `{email, password}` → **200** `AuthResponse` | 401 `INVALID_CREDENTIALS`, 423 `ACCOUNT_LOCKED` (+`retryAfterSeconds`) | 7–9 |
| POST | `/auth/refresh` | Pública | `{refreshToken}` → **200** `AuthResponse` (tokens nuevos) | 401 `SESSION_EXPIRED` | 11, 12 |
| POST | `/auth/logout` | Bearer | `{refreshToken}` → **204** | — (idempotente) | 15 |
| GET | `/auth/me` | Bearer | → **200** `User` | 401 `SESSION_EXPIRED` | 11, 13 |

`AuthResponse = { accessToken, refreshToken, user: { id, email, fullName, role, businessName } }`

### 5.2 Reglas de implementación
- **DTOs:** `email` pasa por `trim()` y `toLowerCase()` antes de validar; `password` debe cumplir `^(?=.*[A-Za-z])(?=.*\d).{8,}$`;
  `fullName` y `businessName` miden 2–80 caracteres después de `trim()`. `businessName` es obligatorio con `ADMIN` y se ignora con `CONSUMER`.
  El `ValidationPipe` va con `whitelist` + `forbidNonWhitelisted`, así un cliente no puede colar campos como `failedLoginAttempts`.
- **Tokens:**
  - Access JWT HS256 de **15 min** con `sub` y `role`.
  - Refresh: 32 bytes aleatorios en base64url, con vida de **30 días deslizante**. Cada `/auth/refresh` revoca el token usado y emite uno nuevo.
  - **Detección de reuso:** si llega un refresh ya revocado, se revocan todos los tokens del usuario (indica robo).
- **Login y bloqueo (CA-8, CA-9):**
  1. Si el usuario no existe, se ejecuta igual un `argon2.verify` contra un hash ficticio y se responde 401. Así el tiempo de respuesta no revela qué correos existen.
  2. Si `lockedUntil > now`, se responde 423 con `retryAfterSeconds`.
  3. Si la contraseña es incorrecta, `failedLoginAttempts++`. Al llegar a 5 → `lockedUntil = now + 15 min` y el contador vuelve a 0.
  4. Si la contraseña es correcta, el contador vuelve a 0, `lockedUntil = null` y se emiten los tokens.
  - *Riesgo aceptado:* el 423 revela que la cuenta existe. La spec lo pide (avisar cuánto falta).
- **Roles en el servidor (CA-14):** `JwtAuthGuard` global (las rutas públicas se marcan con `@Public()`) más `RolesGuard` con `@Roles('ADMIN')`.
  En esta feature no hay endpoints exclusivos de un rol. El guard se prueba con un controlador de prueba en los tests e2e
  y lo usarán las features 002 en adelante.
- **Throttling:** `@nestjs/throttler` en `/auth/login` y `/auth/register` (10 req/min por IP) como defensa adicional.

### 5.3 Formato de error (todas las respuestas no-2xx)
```json
{ "code": "EMAIL_TAKEN", "message": "Ya existe una cuenta con este correo", "details": {} }
```
La app traduce `code` a mensajes; `message` sirve de respaldo. Ante un 400, `details` trae los errores por campo.

### 5.4 Variables de entorno (`.env.example`)
```
DATABASE_URL=postgresql://docagents:docagents@localhost:5432/docagents
JWT_ACCESS_SECRET=cambia-esto-por-un-valor-largo-y-aleatorio
JWT_ACCESS_TTL=15m
REFRESH_TOKEN_TTL_DAYS=30
LOGIN_MAX_ATTEMPTS=5
LOGIN_LOCK_MINUTES=15
AUTH_THROTTLE_LIMIT=10   # req/min por IP en login y registro (los e2e lo suben para no chocar)
PORT=3000
```

## 6. App (Flutter)

### 6.1 Dependencias
`flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `freezed_annotation` + `json_annotation`.
Desarrollo: `build_runner`, `freezed`, `json_serializable`, `mocktail`.
Versiones fijadas en T10 (última estable compatible con Flutter 3.41.3 / Dart 3.11):
`flutter_riverpod ^3.3.2`, `go_router ^17.5.0`, `dio ^5.11.1`, `flutter_secure_storage ^11.2.0`,
`freezed ^3.2.5`, `json_serializable ^6.14.1`, `build_runner ^2.15.1`, `mocktail ^1.0.5`.

### 6.2 Rutas y redirección

| Ruta | Pantalla | Acceso |
|---|---|---|
| `/splash` | SplashScreen (restaurando sesión) | Mientras el estado sea `unknown` |
| `/login` | LoginScreen | Sin sesión |
| `/register` | RegisterScreen | Sin sesión |
| `/admin` | AdminHomeScreen (bienvenida, RN-1.9) | Solo `ADMIN` |
| `/consumer` | ConsumerHomeScreen (bienvenida, RN-1.9) | Solo `CONSUMER` |

`redirect` de `go_router` escucha el `SessionController`:
- `unknown` → `/splash`
- `unauthenticated` → `/login` (permite `/register`)
- `authenticated(ADMIN)` → cualquier ruta que no sea de admin redirige a `/admin` (CA-13, CA-14)
- `authenticated(CONSUMER)` → igual, hacia `/consumer`

Al entrar se usa `go()`, que reemplaza el stack. Así "Atrás" en el home sale de la app y no vuelve al login (caso borde §6).

### 6.3 Estado
- **`SessionController`** (`Notifier<SessionState>`, con estado sellado `SessionUnknown | Authenticated(User) | Unauthenticated(reason?)`).
  Se usa `Notifier` y no `AsyncNotifier` para que "restaurando" sea un estado explícito del dominio y no se mezcle con los
  estados de carga de Riverpod; el router lo lee directamente (T14).
  `reason = sessionExpired` muestra el mensaje de CA-12 en el login.
- **`LoginController` / `RegisterController`:** estado del envío (`idle | submitting | error(Failure)`). Mientras está en `submitting`, el botón queda deshabilitado (CA-6, CA-10).
  Los `TextEditingController` viven en la pantalla, por eso el formulario conserva los datos tras un error (CA-16).
- **Validación en el cliente (CA-5):** `AuthValidators` en `domain` (Dart puro), con las mismas reglas que el backend. Se usan en los `validator:` de los `TextFormField`.

### 6.4 Sesión y red
- **`SecureSessionStorage`** guarda `refreshToken` y un `User` en caché. El access token vive solo en memoria.
- **Arranque (CA-11):** si hay refresh token → `/auth/refresh`.
  - OK → `authenticated`.
  - 401 → se borra el almacenamiento y queda `unauthenticated(sessionExpired)`.
  - **Sin conexión →** se entra con el `User` en caché. La siguiente llamada al servidor valida la sesión.
- **`AuthInterceptor` (dio):** agrega `Authorization: Bearer`. Ante un 401 en una ruta protegida, intenta **una** renovación
  (con un candado para que varias peticiones no renueven a la vez). Si la renovación falla porque la sesión expiró, lo avisa
  por `SessionEvents.onExpired`; el `SessionController` lo escucha y aplica CA-12. Si falla por falta de red, la sesión no se cierra.
  - **Para evitar un ciclo de dependencias** (dio → interceptor → repositorio → dio), `core` expone `sessionRefresherProvider`
    y `lib/composition_root.dart` lo conecta con `AuthRepository.refreshSession()`. Así `core` no importa ninguna feature (T13).
- **Logout (CA-15):** diálogo de confirmación → `POST /auth/logout`. Si falla por red, igual se limpia el dispositivo → `unauthenticated`.
- **`Failure`** (sealed): `NetworkFailure`, `InvalidCredentials`, `EmailTaken`, `AccountLocked(Duration retryAfter)`,
  `SessionExpired`, `ValidationFailure(Map campos)`, `UnknownFailure`. Los mensajes en español viven en presentación.

### 6.5 Entorno local
- `API_BASE_URL` por `--dart-define`: Android emulador → `http://10.0.2.2:3000`; iOS simulador → `http://localhost:3000`.
- **Android:** se permite HTTP en claro **solo en el build debug** (`network_security_config` en `src/debug`). **iOS:** excepción ATS solo para `localhost`.
- **Mínimos de plataforma (T10):**
  - **Android:** `minSdk 24` (default de Flutter 3.41) y `allowBackup="false"`, que recomienda `flutter_secure_storage` para evitar errores de Keystore al restaurar.
  - **iOS:** iOS 15.0, el mínimo que admite Xcode 27. En el simulador se excluye x86_64, porque el engine de Flutter 3.41 es solo arm64.

## 7. Estrategia de pruebas

| CA | Prueba | Dónde |
|---|---|---|
| 1, 2, 5 | Widget test del formulario de registro (campos según rol, errores por campo) + unit tests de `AuthValidators` | mobile |
| 3 | e2e `POST /auth/register` 201 + widget test (navega al home del rol) | backend + mobile |
| 4 | e2e 409 con el correo en otras mayúsculas + mapeo a mensaje en el controller | backend + mobile |
| 6, 10 | Widget test: botón deshabilitado con indicador mientras `submitting` | mobile |
| 7, 8 | e2e login OK / 401 con mensaje idéntico para correo inexistente y contraseña errónea | backend |
| 9 | Unit test de `AuthService` con reloj falso: 5 fallos → 423; a los 15 min se puede entrar | backend |
| 11, 12 | Unit tests de `RestoreSession` (OK / 401 / sin red) + e2e de rotación y reuso del refresh | mobile + backend |
| 13, 14 | Unit tests del `redirect` del router por estado/rol + e2e de `RolesGuard` (403) | mobile + backend |
| 15 | e2e logout revoca el refresh (luego `/auth/refresh` → 401) + widget test del diálogo | backend + mobile |
| 16 | Widget test: `NetworkFailure` muestra el mensaje y conserva los campos | mobile |

Los e2e del backend corren contra una base de datos de pruebas en el mismo Postgres de Docker (`docagents_test`).

## 8. Riesgos y decisiones
- **Almacenar el refresh token en el dispositivo:** `flutter_secure_storage` usa Keychain en iOS y Keystore en Android. Es aceptable para el MVP.
- **Reloj del bloqueo:** `AuthService` recibe un `Clock` inyectable para que los tests no dependan del tiempo real.
- **Codegen (`freezed`/`json_serializable`):** suma un paso de `build_runner`, pero elimina boilerplate y errores en modelos inmutables.
  Se documenta en el README.
- No requiere ADR nuevo: todo cae dentro de ADR-0001.
