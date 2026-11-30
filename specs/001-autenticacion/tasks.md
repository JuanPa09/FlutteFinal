# Tareas 001 — Autenticación y registro

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|chore|test(auth): … [spec-001]`. `[P]` = puede hacerse en paralelo con la anterior.

## Infraestructura
- [x] **T1** — Base del repo: `.gitignore`, `docker-compose.yml` (Postgres 16 + base `docagents_test`), `README.md` inicial · —

## Backend (`apps/backend`)
- [x] **T2** — Scaffold NestJS (TS strict, ESLint/Prettier), `ConfigModule` con validación de env, `.env.example` · —
- [x] **T3** — Prisma: modelos `User` y `RefreshToken`, primera migración, `PrismaService` global · —
- [x] **T4** — `ValidationPipe` global + `AppException` + filtro con formato `{code, message, details}` · CA-5
- [x] **T5** — `PasswordHasher` (argon2id) + `UsersRepository` + tests unitarios · RN-1.7
- [x] **T6** — `TokenService` (JWT de acceso + refresh opaco con hash) + `POST /auth/register` + e2e · CA-2, CA-3, CA-4, CA-5
- [x] **T7** — `POST /auth/login` con bloqueo por intentos (`Clock` inyectable) + unit y e2e · CA-7, CA-8, CA-9
- [x] **T8** — `JwtAuthGuard` global + `@Public()`; `POST /auth/refresh` (rotación + reuso), `POST /auth/logout`, `GET /auth/me` + e2e · CA-11, CA-12, CA-15
- [x] **T9** — `RolesGuard` + `@Roles()` + throttling en login/registro + e2e de 403 · CA-14

## App (`apps/mobile`)
- [x] **T10** [P] — Scaffold Flutter (Android/iOS), dependencias, `analysis_options`, `env.dart`, HTTP en claro solo en debug · —
- [x] **T11** — Dominio: `User`, `Role`, `Failure`, `AuthValidators` + unit tests · CA-5
- [x] **T12** — Datos: cliente dio, DTOs, `AuthRemoteDataSource` (mapeo de errores a `Failure`), `SecureSessionStorage`, `AuthRepositoryImpl` + tests · CA-4, CA-8, CA-9, CA-16
- [x] **T13** — `AuthInterceptor` con renovación única y candado + tests · CA-12
- [x] **T14** — Casos de uso + `SessionController` (restaurar, login, registro, logout, expirar) + tests · CA-11, CA-12, CA-15
- [x] **T15** — `go_router` con redirect por sesión y rol, Splash y homes de bienvenida + tests · CA-13, CA-14, RN-1.9
- [x] **T16** — Pantalla de login + `LoginController` + widget tests · CA-7, CA-8, CA-9, CA-10, CA-16
- [x] **T17** — Pantalla de registro + `RegisterController` + widget tests · CA-1 a CA-6
- [x] **T18** — Cerrar sesión con confirmación en ambos homes + widget test · CA-15

## Validación
- [x] **T19** — README con instrucciones de ejecución, correr todas las suites, prueba en el simulador (automatizada con `integration_test`, ver [validation.md](./validation.md)), marcar la spec como implementada · todos
