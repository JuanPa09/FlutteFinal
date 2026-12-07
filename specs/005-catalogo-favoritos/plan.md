# Plan 005 — Catálogo y favoritos

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-12-01)

> Este documento describe CÓMO se implementa la spec. Debe cumplir con `CLAUDE.md`.

## 1. Resumen técnico
En el backend se agrega un módulo **`catalog`** para el consumidor, separado de `agents` (el espacio del admin). Tiene:
- **Explorar:** lista paginada por cursor, con búsqueda sin tildes (extensión `unaccent` de Postgres) y el filtro
  "Toman pedidos".
- **Ficha:** la información pública de un agente.
- **Favoritos:** una tabla nueva `favorites`.

Todo lo que ve el consumidor se arma con **vistas propias que listan campo por campo lo público** (CA-19): nunca se
reutilizan las vistas del admin. La imagen se sirve con el **mismo endpoint** de la 004, cuya autorización se amplía
(ADR-0007): el admin dueño, o cualquier consumidor si el agente está Publicado.

En la app hay una feature nueva **`catalog`**. El área del consumidor pasa a tener una barra inferior (Explorar y
Favoritos) con un `StatefulShellRoute`. La ficha usa los widgets compartidos de la 004, y la tarjeta compartida suma el
nombre del negocio y un espacio para el botón de favorito.

## 2. Verificación contra la constitución
- [x] Un módulo NestJS por bounded context: `catalog` es lo que ve el consumidor; no toca la gestión de `agents` (§5)
- [x] Autorización por rol en cada endpoint: `@Roles('CONSUMER')` en todo `catalog`; la imagen admite ambos roles
      con reglas distintas (§5, CA-20)
- [x] DTOs validados con `class-validator` (búsqueda, filtro, cursor) (§5)
- [x] Flutter por feature y por capas; los widgets no tienen lógica de negocio y el favorito optimista vive en un
      controller (§4)
- [x] No hay LLM ni secretos nuevos

## 3. Modelo de datos (Prisma)

```prisma
/// Spec 005 (RN-5.4). Se borra con el agente o con el consumidor; se conserva si el agente se despublica.
model Favorite {
  consumerId String
  consumer   User     @relation(fields: [consumerId], references: [id], onDelete: Cascade)
  agentId    String
  agent      Agent    @relation(fields: [agentId], references: [id], onDelete: Cascade)
  createdAt  DateTime @default(now())

  @@id([consumerId, agentId])        // sin duplicados (caso borde: doble toque)
  @@index([consumerId, createdAt])   // CA-13: del más reciente al más antiguo
  @@map("favorites")
}

model Agent {
  // …
  favorites Favorite[]
  @@index([status, publishedAt])     // Explorar: publicados, más recientes primero
}
```

- La migración agrega también `CREATE EXTENSION IF NOT EXISTS unaccent;`, disponible en la imagen oficial de Postgres.
- Se genera con `migrate diff`, se completa a mano con la extensión y se aplica con `migrate deploy`.

## 4. API (`@Roles('CONSUMER')` salvo donde se indica)

| Método | Ruta | Descripción | CA |
|---|---|---|---|
| `GET` | `/catalog/agents?q=&takesOrders=&cursor=` | Página de 20 agentes Publicados → `{ items: CatalogCard[], nextCursor }` | CA-1 a CA-8 |
| `GET` | `/catalog/agents/:id` | Ficha → `CatalogAgent`; 404 si no está Publicado o no existe | CA-9 a CA-11 |
| `GET` | `/catalog/favorites` | Todos sus favoritos, del más reciente al más antiguo → `FavoriteItem[]` | CA-13, CA-14 |
| `PUT` | `/catalog/favorites/:agentId` | Marcar → 204, idempotente; 404 si el agente no está Publicado | CA-12 |
| `DELETE` | `/catalog/favorites/:agentId` | Desmarcar → 204, idempotente; también para agentes despublicados | CA-12, CA-14 |
| `GET` | `/agents/:id/avatar` (**ampliado**) | `ADMIN` dueño (como en la 004) **o** `CONSUMER` si el agente está Publicado; si no, 404 | RN-5.5 |

**Vistas (lista explícita de campos, CA-19):**

```ts
interface CatalogCard {        // Explorar
  id: string; name: string; description: string; businessName: string;
  takesOrders: boolean;        // tipo efectivo = Ventas
  avatarVersion: string | null;
  isFavorite: boolean;
}
interface CatalogAgent extends CatalogCard {   // Ficha
  welcomeMessage: string;      // la efectiva: la del admin o la predeterminada
  suggestedQuestions: string[];
}
interface FavoriteItem {       // Favoritos
  id: string; name: string; businessName: string;
  available: boolean;          // false si dejó de estar Publicado (CA-14)
  description: string | null;  // si no está disponible: null, false y null
  takesOrders: boolean;        // (mismas claves siempre; no se revela nada de un
  avatarVersion: string | null; // agente despublicado; ajuste de la T3)
}
```

Las fuentes, la documentación, las instrucciones, el contacto de respaldo, el estado del análisis y la atención
**nunca** salen de este módulo. Una prueba e2e verifica las claves exactas de cada vista.

### 4.1 Búsqueda y paginación
- **`SearchCatalogDto`:**
  - `q`: opcional; se recorta y se colapsan los espacios; de 2 a 100 caracteres (RN-5.3);
  - `takesOrders`: `'true'` o nada;
  - `cursor`: opcional.
- **Consulta (`$queryRaw`):** se seleccionan los ids de la página y después se cargan con Prisma.
  - Búsqueda: `unaccent(lower(campo)) LIKE '%' || unaccent(lower($q)) || '%'` sobre el nombre, la descripción y el
    nombre del negocio.
  - Los comodines `%`, `_` y `\` del texto del usuario se escapan.
  - "Toman pedidos": el tipo efectivo se calcula en SQL igual que `effectiveTypeOf`. Es Ventas si la instantánea
    vigente sugiere `SALES` y el admin no eligió `INFORMATIVE`.
- **Cursor opaco** (base64url de `publishedAt|id`): orden `publishedAt DESC, id DESC`, estable aunque se publiquen
  agentes mientras el consumidor baja. Si el cursor no se puede leer → 400.
- **`isFavorite`** se resuelve con un `EXISTS` sobre los favoritos del consumidor, en la misma consulta.

### 4.2 Imagen (RN-5.5)
`AgentAvatarController.get` pasa a `@Roles('ADMIN', 'CONSUMER')`. `AgentAvatarService.getForViewer(user, id)`:
- **admin:** como en la 004 (`assertOwned`);
- **consumidor:** solo si el agente está `PUBLISHED`; si no, 404, igual que si no existiera.

Subir y quitar la imagen siguen siendo solo del admin.

### 4.3 Concurrencia y bordes
- **Marcar favorito:** `INSERT … ON CONFLICT DO NOTHING`, dentro de una consulta que verifica que el agente esté
  Publicado (caso borde: doble toque). Si el agente se despublica justo después, el favorito queda y aparece como "No
  disponible por ahora".
- **Desmarcar:** `deleteMany` (idempotente).

## 5. App (Flutter)

### 5.1 Feature `lib/features/catalog/`
- **domain:** entidades `CatalogCard`, `CatalogAgent`, `FavoriteItem` y `CatalogPage` (`items`, `nextCursor`); el
  contrato `CatalogRepository`; los casos de uso `BrowseCatalog(query, takesOrders, cursor)`, `GetCatalogAgent`,
  `ListFavorites` y `SetFavorite(agentId, favorite)`.
  `BrowseCatalog` normaliza la búsqueda y, con menos de 2 caracteres, no busca (RN-5.3).
- **data:** DTOs, `CatalogRemoteDataSource` y `CatalogRepositoryImpl`. La imagen se descarga del mismo
  `/agents/:id/avatar`, con su propio provider. Así la feature no depende de `agents`.
- **presentation:**
  - `ExploreController`: un `AsyncNotifier` con los ítems, el cursor, la búsqueda, el filtro y `loadingMore`. La
    búsqueda espera 300 ms sin cambios antes de pedir resultados, y una respuesta vieja no pisa una nueva (se
    descarta si cambió la búsqueda).
  - `FavoritesController`: la lista de "Favoritos".
  - `FavoriteToggleController`: el estado **optimista** compartido por las tarjetas, la ficha y la lista (CA-12).
    Guarda un mapa `agentId → bool` que tiene prioridad sobre lo que trajo el servidor. Si la llamada falla, revierte
    y avisa (CA-18). Al terminar, invalida "Favoritos".
  - Pantallas: `ExploreScreen`, `FavoritesScreen` y `CatalogAgentScreen` (la ficha).

### 5.2 Navegación
- `/consumer` pasa a ser un `StatefulShellRoute.indexedStack` con dos ramas:
  - `/consumer` (Explorar);
  - `/consumer/favorites` (Favoritos).

  Cada rama conserva su posición de desplazamiento al cambiar de pestaña. La barra inferior es un `NavigationBar`.
- **Ficha:** `/consumer/agents/:id`, sin barra inferior, encima del shell.
- **Cuenta:** el menú "Cuenta" con "Cerrar sesión" queda en la barra superior, como en "Mis agentes" (CA-17).
- Se elimina la pantalla provisional `consumer_home`.

### 5.3 Pantallas
| Pantalla | Contenido | CA |
|---|---|---|
| **Explorar** | `SearchBar` + `FilterChip` "Toman pedidos"; lista de `AgentPublicCard` con el negocio y un botón ♡; carga más al acercarse al final; deslizar para actualizar; estado vacío; "No encontramos agentes para «x»" con "Limpiar búsqueda"; error con "Reintentar" | CA-1 a CA-8, CA-12, CA-18 |
| **Ficha** | Encabezado (imagen, nombre, "de <negocio>", "Toma pedidos", descripción), ♡ en la barra superior, `ChatWelcomeView` sin poder enviar y "Conversar" deshabilitado con "Disponible pronto"; un 404 muestra "Este agente no está disponible por ahora" | CA-9 a CA-12 |
| **Favoritos** | Lista del más reciente al más antiguo; los no disponibles van atenuados, con "No disponible por ahora" y solo el botón "Quitar"; estado vacío | CA-12 a CA-15 |

### 5.4 Cambios en los widgets compartidos (004)
`AgentPublicCard` suma dos parámetros opcionales:
- `businessName`, que se muestra como "de Tienda Natural";
- `trailing`, para el botón de favorito.

La vista previa del admin pasa el `businessName` del usuario en sesión (CA-2 y la nota en la 004). Los widgets
siguen recibiendo datos simples.

## 6. LLM / MCP
No aplica.

## 7. Estrategia de pruebas

### 7.1 Backend
| CA / RN | Prueba | Dónde |
|---|---|---|
| RN-5.3 | Normalización de la búsqueda y escape de `%` y `_`; cursor de ida y vuelta, cursor inválido | `catalog-query.spec.ts` |
| CA-1 a CA-3, RN-5.1, RN-5.2 | Solo Publicados; orden; páginas de 20 con `nextCursor`; un agente publicado durante la paginación no duplica ni salta ítems | `catalog.e2e-spec.ts` |
| CA-6 a CA-8, RN-5.3 | Búsqueda sin tildes ni mayúsculas en nombre, descripción y negocio; `%` literal; filtro y combinación; 1 carácter → 400 | `catalog.e2e-spec.ts` |
| CA-9 a CA-11 | Ficha con la bienvenida efectiva y las preguntas; 404 en Borrador, eliminado o inexistente | `catalog.e2e-spec.ts` |
| CA-19 | **Claves exactas** de `CatalogCard`, `CatalogAgent` y `FavoriteItem` (sin instrucciones, contacto, fuentes, análisis ni atención) | `catalog.e2e-spec.ts` |
| CA-12 a CA-16, RN-5.4 | Marcar y desmarcar, idempotente; orden; despublicado → `available: false` y se puede quitar; republicado → disponible; eliminado → desaparece; los favoritos de otro consumidor no se ven | `favorites.e2e-spec.ts` |
| RN-5.5 | Consumidor: imagen de un Publicado sí, de un Borrador → 404; admin: igual que en la 004 | `agent-avatar.e2e-spec.ts` (ampliado) |
| CA-20 | Admin → 403 en todo `/catalog`; sin sesión → 401 | e2e |

### 7.2 App
| CA | Prueba |
|---|---|
| — | Unitarias de entidades, DTOs (campos que faltan, valores desconocidos), repositorio y casos de uso |
| CA-1 a CA-8 | Widget de Explorar: tarjetas con el negocio, cargar más al bajar, vacío, búsqueda con espera (y que una respuesta vieja no pise una nueva), sin resultados → limpiar, filtro, deslizar para actualizar, error |
| CA-9 a CA-11 | Widget de la ficha: contenido, preguntas sin acción, "Conversar" deshabilitado, no disponible |
| CA-12 a CA-15 | `FavoriteToggleController` (optimista, revierte al fallar, sin duplicar con doble toque); widget de Favoritos (orden, no disponible, quitar, vacío) |
| CA-17, CA-20 | Navegación con la barra inferior, "Cerrar sesión", el consumidor no entra a `/admin` (ya en 001) |
| Punta a punta | Integración en simulador: el admin publica dos agentes (preparados por HTTP en la propia prueba, sin repetir el flujo de la 004) → consumidor: explorar, buscar sin tilde, filtrar, abrir la ficha, marcar favorito, verlo en Favoritos → el agente se despublica → aparece "No disponible por ahora" |

## 8. Riesgos y decisiones
- **Búsqueda con `unaccent` + `LIKE`, sin índice de texto:** suficiente para el MVP (cientos de agentes). Si crece, se
  agrega un índice de trigramas (`pg_trgm`) sobre una expresión inmutable, sin cambiar la API.
- **Favoritos sin paginación:** un consumidor tendrá pocos. Si hiciera falta, se paginan con el mismo cursor.
- **Dos rutas para el tipo efectivo** (SQL y TypeScript): una prueba e2e compara el filtro "Toman pedidos" con el
  `effectiveType` del detalle del admin, para que no se desalineen.
- **Imagen por el mismo endpoint con dos reglas:** se cumple lo que dice el ADR-0007; no hace falta uno nuevo.
- **Barra inferior con `StatefulShellRoute`:** las specs 006 (Conversaciones) y 008 (Mis pedidos) solo agregan ramas.
