# Validación 002 — Gestión de agentes

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md)
- **Fecha:** 2026-12-01
- **Resultado:** ✅ Los 23 criterios de aceptación y las reglas RN-2.1 a RN-2.9 están cubiertos y en verde.

## Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint) + build | ✅ sin errores |
| Backend: unitarias (Vitest) | ✅ 113/113 |
| Backend: e2e contra Postgres (Vitest + supertest) | ✅ 85/85 |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 271/271 |
| **Integración de punta a punta** en iPhone 17 Pro (iOS 26.2, simulador) contra el backend real | ✅ 5/5 (4 de la spec 001 + 1 de la 002) |

La prueba [agents_flow_test.dart](../../apps/mobile/integration_test/agents_flow_test.dart) recorre la feature completa: registro
de un admin, "Mis agentes" vacío, crear un agente, URL local rechazada, URL pública agregada y normalizada, URL duplicada,
**subida real** de un PDF con tildes en el nombre y de un ejecutable disfrazado de `.pdf` (rechazado por el servidor),
quitar una fuente, la lista con el conteo, reabrir la app, nombre duplicado y eliminar el agente.

Solo se simula el selector de archivos del sistema, que no se puede manejar desde una prueba: entrega archivos reales del disco del simulador.

**Verificación posterior en el servidor:** 0 agentes, 0 fuentes y **0 archivos** en el almacenamiento de la prueba. El PDF
subido se borró junto con el agente (CA-9). La base y el almacenamiento de desarrollo quedaron intactos.

## Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget · **INT** = integración en simulador.

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | "Mis agentes" con nombre, estado y fuentes | BE `agents` lista · AW `agents_list_screen_test` "CA-1" · AU `agents_controllers_test` · INT |
| CA-2 | Orden por última modificación | BE "CA-1/CA-2" (editar mueve arriba) · BE `sources-url` "CA-2" · AW "CA-2" · AU detalle invalida la lista |
| CA-3 | Estado vacío con "Crear mi primer agente" | BE lista vacía · AW "CA-3" · INT |
| CA-4 | "Cerrar sesión" disponible en "Mis agentes" | AW `logout_test` "spec 002 CA-4" y logout del admin · INT (spec 001, menú de cuenta) |
| CA-5 | Nombre obligatorio y descripción opcional, validados | BE "CA-5" ×4 · AU `agent_validators_test`, `agents_usecases_test` · AW `agent_form_screen_test` "CA-5", límites de 60/300 · INT |
| CA-6 | Nace en Borrador, aparece en la lista y abre el detalle | BE "CA-6" · AW "CA-5/CA-6" (reemplaza el formulario por el detalle) · INT |
| CA-7 | Nombre repetido sin distinguir mayúsculas | BE "CA-7" ×3 (incluye otro admin y carrera simultánea) · AW "CA-7" · INT |
| CA-8 | Editar con las mismas reglas | BE `agents` editar ×4 · AW `agent_form_screen_test` editar ×4 |
| CA-9 | Eliminar con confirmación, permanente, con sus fuentes | BE eliminar + archivos borrados del disco · AW `agent_detail_screen_test` "CA-9" · INT (+ verificación del disco) |
| CA-10 | Límite de agentes | BE "CA-10" · AW "CA-10" |
| CA-11 | Subir uno o varios archivos del teléfono | AU `upload_queue_controller_test` · AW `upload_ui_test` · INT (dos archivos a la vez) |
| CA-12 | Formato no permitido | BU `file-inspector.spec` · BE 415 · AU `file_rules_test` · AW `upload_ui_test` |
| CA-13 | Más de 20 MB | BE 413 (multer corta la subida) · AU `file_rules_test`, cola · AW `upload_ui_test` |
| CA-14 | Contenido que no corresponde al formato | BU ejecutable/PNG/PDF disfrazados · BE 422 · AW reintento · INT `factura.pdf` |
| CA-15 | Progreso por archivo; un fallo no detiene al resto; reintento | AU `agents_remote_data_source_test` (progreso real multipart), cola ×4 · AW `upload_ui_test` · INT |
| CA-16 | URL http/https bien formada | BU `url-normalizer.spec` · BE 400 ×4 · AU validadores · AW diálogo · INT |
| CA-17 | Direcciones locales o internas rechazadas | BU `url-safety-policy.spec` (IPv4/IPv6, decimal, hex, DNS privado) · BE 422 ×6 · AU validadores · AW diálogo ×2 · INT |
| CA-18 | URL repetida | BU normalización · BE 409 · AW diálogo · INT (mayúsculas distintas) |
| CA-19 | Fuentes con tipo, nombre, tamaño, fecha y "Pendiente de procesar" | BE detalle · AU `agents_repository_impl_test` · AW `agent_detail_screen_test` "CA-19" · INT |
| CA-20 | Quitar fuente con confirmación | BE borra fila y archivo · AU controller · AW confirmar/cancelar · INT |
| CA-21 | Límite de fuentes | BE URL y archivo (sin archivos huérfanos) · AU cola (cuenta las subidas en curso) · AW aviso "N archivos no se subieron" |
| CA-22 | Agente ajeno = inexistente | BE 404 en las 7 rutas + consumidor 403 · AU `NotFoundFailure` sin reintentos · AW "Este agente no existe" |
| CA-23 | Sin conexión: mensaje y datos conservados | AU mapeo de red · AW formulario, diálogo de URL, lista con "Reintentar" |

## Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-2.1 un dueño, varios agentes | BE lista solo propia; otro admin puede repetir el nombre |
| RN-2.2 nace en Borrador | BE "CA-6" · AW estado "Borrador" |
| RN-2.3 nombre 3–60 único, descripción ≤ 300 | BE "CA-5", "CA-7" · AU validadores · AW límites de longitud |
| RN-2.4 formatos por contenido, 20 MB | BU `FileInspector` (incluye CSV en Latin-1) · BE 413/415/422 |
| RN-2.5 solo esa página, http/https público | BU/BE política anti-SSRF (ADR-0005) |
| RN-2.6 20 agentes / 20 fuentes | BE con límites inyectados · AU cola |
| RN-2.7 archivos solo para su admin | BE: las respuestas nunca incluyen `storageKey` ni `mimeType`; no hay endpoint de descarga |
| RN-2.8 eliminación permanente | BU `LocalFileStorage` · BE disco vacío tras eliminar · INT |
| RN-2.9 publicado no se elimina | BE 409 `AGENT_PUBLISHED` · AW mensaje "Despublica el agente…" |

## Hallazgos durante la implementación

- **T4:** el plan exigía UTF-8 para TXT/MD/CSV, pero eso habría rechazado los CSV de Excel en Windows ("Jabón" en Latin-1).
  Se cambió a "sin bytes nulos ni caracteres de control", y decodificar queda para la spec 003. Se agregó `EMPTY_FILE`.
- **T3:** también se rechazan los hosts de una sola palabra (`http://intranet/`); se actualizó el ADR-0005.
- **T7:** multer decodifica los nombres de archivo como Latin-1 por defecto; con `defParamCharset: 'utf8'` "Catálogo Jabón.pdf" llega bien.
- **T9:** dos métodos del repositorio no eran `async` y dejaban escapar errores síncronos (el mismo patrón de la spec 001). Los tests lo detectaron.
- **T10:** Riverpod 3 reintenta solo los providers que fallan (hasta 10 veces). Se desactivó con `noRetry` para mostrar los errores de inmediato.
- **T11:** al reutilizar la confirmación de logout, el indicador de carga quedaba detrás del diálogo; un test lo detectó.
- **T15:** el script de integración usaba la carpeta de archivos de desarrollo; ahora usa una temporal propia (`KEEP_STORAGE=1` para inspeccionarla).
- **Mejora transversal:** el 429 (demasiadas peticiones), que en la spec 001 quedó como limitación, ahora tiene su propio mensaje (T8).
