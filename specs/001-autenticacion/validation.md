# Validación 001 — Autenticación y registro

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md)
- **Fecha:** 2026-11-30
- **Resultado:** ✅ Los 16 criterios de aceptación y las reglas RN-1.1 a RN-1.9 están cubiertos y en verde.

## Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint) + build | ✅ sin errores |
| Backend: unitarias (Vitest) | ✅ 17/17 |
| Backend: e2e contra Postgres (Vitest + supertest) | ✅ 34/34 |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 156/156 |
| **Integración de punta a punta** en iPhone 17 Pro (iOS 26.2, simulador) contra el backend real | ✅ 4/4 |

La prueba de integración ([auth_flow_test.dart](../../apps/mobile/integration_test/auth_flow_test.dart)) usa
la app real, la red, el Keychain de iOS y el backend con Postgres. Reemplaza la "prueba manual" del plan, porque
es repetible: `scripts/integration-test.sh <dispositivo>`. Después de ejecutarla se verificó en la base de datos que el
estado del servidor coincide con lo que mostró la app: admin bloqueado y sin sesiones activas, y tokens revocados
tras detectar el reuso.

## Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget · **INT** = integración en simulador.

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | Registro pide nombre, correo, contraseña, confirmación y rol | AW `register_screen_test` "CA-1" · AU `auth_validators_test` role |
| CA-2 | Admin debe indicar nombre del negocio | BE `auth-register` "CA-2" ×2 · AW "CA-2" ×2 · AU `usecases_test` Register · INT recorrido admin |
| CA-3 | Registro válido crea cuenta, inicia sesión y lleva al home del rol | BE "CA-3" · AW "CA-3" ×2 · AU `session_controller_test` · INT recorridos admin y consumidor |
| CA-4 | Correo ya registrado → "Ya existe una cuenta con este correo" | BE "CA-4" (mayúsculas distintas) · AU `api_error_mapper_test`, `auth_remote_data_source_test` · AW "CA-4" · INT recorrido admin |
| CA-5 | Errores por campo antes de enviar | AU `auth_validators_test` · AW "CA-5" (local y del servidor) · BE "CA-5" ×5 · BU `flattenValidationErrors` |
| CA-6 | Indicador de carga y sin envíos duplicados (registro) | AW "CA-6" |
| CA-7 | Login correcto lleva al home del rol | BU `auth.service.spec` · BE `auth-login` "CA-7" · AW `login_screen_test` "CA-7" · INT recorrido admin |
| CA-8 | Credenciales incorrectas → mensaje genérico idéntico | BU "CA-8" (incluye tiempo constante) · BE "CA-8" (cuerpos idénticos) · AW "CA-8" · INT ×4 intentos |
| CA-9 | 5 fallos → bloqueo de 15 min con tiempo restante | BU "CA-9" ×3 (reloj falso) · BE "CA-9" · AU `failure_messages_test` · AW "CA-9" · INT 5.º intento |
| CA-10 | Indicador de carga y sin envíos duplicados (login) | AW "CA-10" (botón, Enter del teclado) |
| CA-11 | Con sesión activa entra sin pedir credenciales | BE `auth-session` "CA-11" · AU `restore_session` ×6 (incluye offline) · AU `session_controller_test` · AW `navigation_test` · INT reapertura de la app |
| CA-12 | Sesión expirada → login con "Tu sesión expiró…" | BE token vencido/revocado/reuso · AU `auth_interceptor_test`, `auth_repository_impl_test` · AW `navigation_test`, `login_screen_test` · INT reuso de refresh token |
| CA-13 | Admin → panel; consumidor → catálogo | AU `redirect_test` · AW `navigation_test` · INT ambos recorridos |
| CA-14 | Impedir pantallas de otro rol (app y servidor) | BE `auth-guards` 403 · AU `redirect_test` (incluye `/administrador`) · AW `navigation_test` ×2 · INT recorrido consumidor |
| CA-15 | Cerrar sesión con confirmación, invalida y limpia | BE logout revoca + idempotente · AU `auth_repository_impl_test` (aun sin red) · AW `logout_test` ×6 · INT recorrido admin (+ verificación en BD) |
| CA-16 | Sin conexión → mensaje y se conservan los datos | AU `api_error_mapper_test` · AW login y registro · INT servidor inalcanzable (socket real de iOS) |

## Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-1.1 correo único, sin distinguir mayúsculas | BU `normalizeEmail` · BE registro/login con mayúsculas · AU validadores · INT login en mayúsculas |
| RN-1.2 contraseña ≥ 8, letra + número, confirmación | BE "CA-5" · AU validadores · AW "CA-5" |
| RN-1.3 / RN-1.4 longitudes de nombre y negocio | BE "CA-5" · AU validadores |
| RN-1.5 rol fijo | No existe ningún endpoint ni pantalla para cambiarlo; `forbidNonWhitelisted` rechaza campos extra (BE) |
| RN-1.6 sesión de 30 días deslizante | BE "RN-1.6" (nuevo vencimiento ≈ 30 días en cada rotación) |
| RN-1.7 contraseñas nunca en texto plano | BU `password-hasher.spec` · BE hash argon2id en BD |
| RN-1.8 registro libre como admin | BE "CA-2" (registro de admin sin aprobación) |
| RN-1.9 homes de bienvenida con "Cerrar sesión" | AW `navigation_test`, `logout_test` |

## Hallazgos durante la implementación

- **T14:** un caso de uso no `async` dejaba escapar errores síncronos fuera del `Future`. Se corrigió en el código.
- **T19:** el script de integración arrancaba el backend fuera de su carpeta y no encontraba `.env`. La validación de
  configuración (T2) lo detectó con un mensaje claro; se corrigió el script.
- **Limitación conocida:** un 429 (más de 10 intentos por minuto) se muestra como error genérico, porque la spec no define un
  mensaje propio para ese caso.
