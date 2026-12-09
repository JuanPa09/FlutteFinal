# Validación 005 — Catálogo y favoritos

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md)
- **Fecha:** 2026-12-01
- **Resultado:** ✅ Los 20 criterios de aceptación y las reglas RN-5.1 a RN-5.5 están cubiertos y en verde. Esta spec
  no llama al LLM, así que no requiere una evaluación con costo.

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 229/229 (18 archivos) |
| Backend: e2e contra Postgres | ✅ 239/239 (15 archivos) |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 499/499 |
| **Integración de punta a punta** en iPhone 17 Pro (simulador) contra el backend real | ✅ 8/8: 4 de la spec 001, 1 de la 002, 1 de la 003, 1 de la 004 y 1 de la 005 |

La prueba [catalog_flow_test.dart](../../apps/mobile/integration_test/catalog_flow_test.dart) **prepara los datos por HTTP**
(`ApiSeeder`, sin repetir en pantalla los flujos de las specs 002 a 004): dos admins de negocios distintos publican
un agente cada uno, y uno sube su logo. Después, como consumidor:
1. Ve los dos agentes con su negocio; el que tiene logo lo muestra y el otro, sus iniciales (CA-1, CA-2, RN-5.5).
2. Busca "jabon" sin tilde (CA-6).
3. Busca algo sin resultados y usa "Limpiar búsqueda" (CA-8).
4. Filtra "Toman pedidos" (CA-7).
5. Abre la ficha: bienvenida predeterminada y "Conversar" deshabilitado con "Disponible pronto"; lo marca como
   favorito (CA-9, CA-10, CA-12).
6. Lo ve en Favoritos (CA-13).
7. El admin lo **despublica** por HTTP: al actualizar aparece "No disponible por ahora", y "Quitar" lo saca (CA-14).
8. Ya no aparece en Explorar (RN-5.1).

**Verificación posterior en la base de pruebas:** el agente con logo sigue Publicado y con imagen; el otro quedó
en Borrador; el consumidor terminó sin favoritos. Coincide con lo que mostró la app.

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget · **INT** = integración en simulador.

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | Explorar con los Publicados de todos los negocios | BE `catalog` (solo Publicados, otro negocio, orden) · AW `consumer_shell_test`, `explore_screen_test` · INT |
| CA-2 | Tarjeta de la 004 con el negocio | BE (claves exactas, negocio) · AW `agent_widgets_test` (negocio, acción, 320 px), `explore_screen_test` · AW vista previa del admin con su negocio · INT |
| CA-3 | Carga progresiva | BU cursor · BE (páginas de 20, sin repetir ni saltar aunque se publique otro) · AW (página siguiente al bajar; error con "Reintentar" sin reintentos automáticos, verificado con mutación) |
| CA-4 | Sin agentes → mensaje | BE · AW |
| CA-5 | Deslizar para actualizar | AW · INT |
| CA-6 | Buscar sin mayúsculas ni tildes en nombre, descripción y negocio | BU (normalización, escape de `%` y `_`) · BE (8 casos, `%` literal) · AU `normalizeSearch` · AW (espera de 300 ms; una respuesta vieja no pisa a la nueva) · INT |
| CA-7 | Filtro "Toman pedidos", combinable | BE (respeta la anulación a Informativo; coincide con el tipo del admin) · AW · INT |
| CA-8 | Sin resultados → mensaje y limpiar | AW (búsqueda y solo filtro) · INT |
| CA-9 | Ficha completa | BE (claves exactas, bienvenida efectiva o propia) · AW `catalog_agent_screen_test` · INT |
| CA-10 | "Conversar" deshabilitado hasta la 006 | AW · INT |
| CA-11 | No disponible si se despublicó o eliminó | BE (Borrador, eliminado, inexistente, al despublicarse) · AW (mensaje y "Volver a Explorar") |
| CA-12 | Favorito al instante, desde la tarjeta y la ficha | BE (idempotente, `isFavorite`) · AU `FavoriteToggleController` (optimista, revierte, en orden ante doble toque verificado con mutación) · AW (Explorar, ficha → Explorar, Favoritos) · INT |
| CA-13 | Favoritos del más reciente al más antiguo | BE · AW · INT |
| CA-14 | Despublicado: atenuado, sin ficha, "Quitar"; vuelve si se republica | BE (sin detalles, se puede quitar, vuelve) · AW · INT |
| CA-15 | Sin favoritos → mensaje | AW · INT |
| CA-16 | Favoritos de la cuenta, en cualquier dispositivo | BE (otra sesión de la misma cuenta los ve) |
| CA-17 | Barra inferior y "Cerrar sesión" | AW `consumer_shell_test` (pestañas, "Cuenta" en ambas, ficha sin barra) · AW `logout_test` (cierre en curso sin repetir) |
| CA-18 | Errores de conexión; favorito que falla vuelve atrás | AW (Explorar, más resultados, ficha, favorito con mensaje) |
| CA-19 | Solo lo público | BE: **claves exactas** de tarjeta, ficha y favorito; sin instrucciones, contacto, conocimiento ni datos de un despublicado |
| CA-20 | Admin sin acceso; favoritos privados | BE (403 del admin en `/catalog/*`, 401 sin sesión, otro consumidor no los ve) · AW (un admin no entra al área del consumidor) |

## 3. Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-5.1 solo Publicados | BE · INT |
| RN-5.2 más recientes primero | BE (orden y desempate estable) |
| RN-5.3 búsqueda normalizada, mínimo 2 caracteres | BU · BE (1 carácter → 400; vacío = sin búsqueda) · AU · AW |
| RN-5.4 favoritos: sin duplicados, cascada al eliminar, se conservan al despublicar | BE |
| RN-5.5 imagen de los Publicados para consumidores | BE `agent-avatar` (Publicado con ETag; Borrador y despublicado → 404) · AU · INT (logo visible) |

## 4. Decisiones aplicadas durante la implementación

- **Favoritos no disponibles con las mismas claves** (T3): `description`, `takesOrders` y `avatarVersion` llegan como
  `null`/`false` en lugar de omitirse. La forma es única y no se revela nada de un agente despublicado. Se anotó en el
  plan.
- **La descarga de bytes se comparte** (`core/network/bytes_request.dart`, T5): la usan `agents` y `catalog`, así la
  corrección de la T7 de la 004 (errores en bytes) aplica a los dos.
- **Se eliminaron la pantalla provisional del consumidor, `LogoutButton` y `WelcomePanel`** (T7), que quedaron sin
  uso. El menú "Cuenta" asume el requisito de la 001 (CA-15): muestra el cierre en curso y no lo deja repetir.
- **`ChatWelcomeView` suma un espacio para detalles bajo el nombre y `TakesOrdersLabel` pasa a ser público** (T10),
  para la ficha. La 006 los reutilizará.

## 5. Hallazgos

- **T8, reintentos automáticos sin red:** al fallar la carga de la página siguiente, cada desplazamiento la volvía a
  pedir y el mensaje con "Reintentar" desaparecía. Sin conexión, eso es un pedido por desplazamiento. Ahora, después
  de un error, solo "Reintentar" la vuelve a pedir; una prueba lo verifica y falla si se quita la condición.
- **T9, carrera del doble toque:** sin ordenar los envíos, "marcar" y "desmarcar" podían llegar al servidor al
  revés. Los envíos de un mismo agente van en orden; la prueba falla si se quita.
- **T3, prueba con fechas iguales:** dos favoritos marcados en el mismo milisegundo podían ordenarse distinto; la
  prueba fija las fechas.
- **Pruebas de la 001 ajustadas** (T7): la pantalla provisional del consumidor fue reemplazada por Explorar.
- **Android (2026-12-09):** la integración completa también pasó en el emulador de Android (S23, Android 16, API 36):
  12/12, con el código de la 012 ya en `main`.
