# Spec 011 — Corrección del catálogo

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md)), incluida la evaluación con Claude real
- **Depende de:** 000 (Aprobada), 003 (Implementada), 004 (Implementada), 006 (Implementada)
- **Se implementa antes de:** 007 (MCP interno), que expone el catálogo, y 008 (pedidos), que usa sus precios
- **Última actualización:** 2026-12-08

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
En la spec 003 el sistema arma el **catálogo** de un agente de Ventas leyendo su documentación, y el admin solo puede
corregirlo cambiando el documento y volviendo a procesarlo (003, §7). Eso no alcanza en tres situaciones comunes:

1. El documento está bien, pero el sistema leyó mal un precio.
2. El mismo producto aparece con **dos precios** (por ejemplo, el catálogo de enero y el de febrero) y el admin no
   puede o no quiere editar los documentos (003, caso borde de posibles duplicados).
3. Un producto aparece en la documentación, pero el negocio ya no lo vende.

Con las specs 007 y 008, el catálogo deja de ser informativo: es lo que el agente ofrece y lo que se cobra en un
pedido. Antes de eso, el admin necesita poder **corregir precios y retirar productos** desde la app, y que esas
correcciones **sobrevivan** cuando la documentación se vuelve a analizar.

## 2. Actores
- **Administrador:** dueño del agente. Revisa el catálogo, corrige precios, resuelve posibles duplicados y retira
  productos.
- **Sistema:** guarda las correcciones, las vuelve a aplicar después de cada análisis y avisa cuando la documentación
  cambió.
- **Consumidor:** no ve el catálogo fuera del chat (005, §Fuera de alcance), pero el agente le responde con los
  precios corregidos.

## 3. Historias de usuario
- **HU-1:** Como admin, quiero corregir el precio de un producto que el sistema leyó mal, sin tener que editar mi
  documento.
- **HU-2:** Como admin, quiero elegir el precio correcto de un producto que aparece repetido con precios distintos.
- **HU-3:** Como admin, quiero retirar del catálogo un producto que ya no vendo, aunque siga en la documentación.
- **HU-4:** Como admin, quiero que mis correcciones se mantengan cuando agrego fuentes o vuelvo a procesar.
- **HU-5:** Como admin, quiero enterarme si mi documentación cambió el precio de un producto que yo había corregido.
- **HU-6:** Como admin, quiero deshacer una corrección y volver al precio de la documentación.

## 4. Criterios de aceptación (formato EARS)

### Ver el catálogo
- **CA-1:** CUANDO el admin abre el catálogo de un agente de Ventas, EL SISTEMA DEBE mostrar cada producto con su
  precio **vigente** e indicar cuáles tienen el precio **corregido** por el admin y cuáles están **retirados**.
- **CA-2:** CUANDO un producto tiene el precio corregido, EL SISTEMA DEBE mostrar también el precio que dice la
  documentación, para que el admin sepa qué reemplazó.

### Corregir un precio
- **CA-3:** CUANDO el admin corrige el precio de un producto y lo guarda, EL SISTEMA DEBE usar ese precio desde ese
  momento en el catálogo y en el chat, también si el agente está Publicado (como RN-4.6).
- **CA-4:** SI el precio no es un número mayor que 0, tiene más de 2 decimales o es mayor que el máximo de RN-11.4,
  ENTONCES EL SISTEMA NO DEBE guardarlo y DEBE mostrar el motivo junto al campo.
- **CA-5:** CUANDO el admin elige **"Usar el precio del documento"** en un producto corregido, EL SISTEMA DEBE quitar
  la corrección y volver al precio de la documentación.
- **CA-6:** SI el admin intenta salir con una corrección sin guardar, ENTONCES EL SISTEMA DEBE pedir confirmación para
  descartarla (como 004, CA-7).

### Posibles duplicados
- **CA-7:** CUANDO un producto aparece varias veces con precios distintos (003, posible duplicado), EL SISTEMA DEBE
  mostrarlos **agrupados**, con los precios que encontró, y ofrecer **"Elegir el precio"**.
- **CA-8:** CUANDO el admin elige uno de los precios encontrados o escribe otro, EL SISTEMA DEBE dejar **un solo
  producto** con ese precio y quitar el aviso de posible duplicado.
- **CA-9:** MIENTRAS haya posibles duplicados sin resolver, EL SISTEMA DEBE mostrar un aviso en el catálogo con
  cuántos quedan. No bloquean la publicación, pero un agente Publicado de Ventas con duplicados sin resolver
  **necesita atención** (RN-11.7).

### Retirar un producto
- **CA-10:** CUANDO el admin retira un producto, EL SISTEMA DEBE dejar de ofrecerlo en el chat y mostrarlo en el
  catálogo como **retirado**, con la opción **"Volver a ofrecer"**.
- **CA-11:** SI el producto es el **último** que se ofrece en un agente de Ventas, ENTONCES EL SISTEMA NO DEBE
  permitir retirarlo y DEBE explicar que, para dejar de vender, puede cambiar el agente a Informativo (003, CA-12).

### Después de un nuevo análisis
- **CA-12:** CUANDO termina un nuevo análisis (003, CA-16, CA-17), EL SISTEMA DEBE volver a aplicar las correcciones
  y los retiros a los productos que sigan en la documentación, reconociéndolos por su nombre (RN-11.2).
- **CA-13:** SI el nuevo análisis encuentra un precio **distinto** al que la documentación decía cuando el admin hizo
  la corrección, ENTONCES EL SISTEMA DEBE **mantener la corrección** y avisarle al admin en el catálogo: "Tu documento
  ahora dice Q50,00. Tu corrección: Q45,00", con las opciones **"Mantener mi precio"** y **"Usar el del documento"**.
  Al elegir, el aviso desaparece.
- **CA-14:** SI un producto corregido o retirado ya no aparece en la documentación, ENTONCES EL SISTEMA DEBE
  **conservar la corrección en espera**, mostrar en el catálogo "Ya no encontramos «X» en tu documentación" con la
  opción **"Descartar corrección"**, y volver a aplicarla si el producto reaparece en un análisis posterior.
- **CA-15:** SI un producto que el admin resolvió como duplicado vuelve a aparecer con un precio nuevo distinto de los
  que había, ENTONCES EL SISTEMA DEBE volver a marcarlo como posible duplicado, conservando el precio elegido.

### Chat
- **CA-16:** CUANDO el consumidor pregunta por un producto con precio corregido, el agente DEBE responder con el
  precio **corregido**, aunque la documentación diga otro.
- **CA-17:** CUANDO el consumidor pregunta por un producto retirado, el agente DEBE decir que **no está disponible**
  por ahora, sin dar su precio, y ofrecer los productos que sí están o el contacto de respaldo.
- **CA-19:** CUANDO el consumidor pregunta el precio de un producto con posible duplicado sin resolver, el agente NO
  DEBE elegir uno de los precios: DEBE decir que no puede confirmarlo y compartir el contacto de respaldo si existe.

### Privacidad
- **CA-18:** Solo el admin dueño del agente puede ver y cambiar las correcciones (como 003, CA-20). El consumidor
  nunca ve el precio original ni sabe que hubo una corrección.

## 5. Reglas de negocio
- **RN-11.1:** La **documentación** sigue siendo la fuente del catálogo: el admin corrige y retira productos que el
  sistema encontró, pero **no agrega** productos nuevos (eso se hace en el documento).
- **RN-11.2:** Una corrección pertenece al **agente**, no a un análisis: se guarda con el nombre del producto y se
  vuelve a aplicar después de cada análisis. Dos nombres son el mismo producto si coinciden sin distinguir
  mayúsculas, tildes ni espacios (la misma regla que detecta duplicados en la 003).
- **RN-11.3:** Prioridad de precios: **corrección del admin > documentación**. En el chat, las reglas de la plataforma
  siguen por encima de todo (RN-4.3), y los precios del catálogo vigente están por encima de los de la documentación.
- **RN-11.4:** Un precio corregido es mayor que 0, tiene hasta 2 decimales y es menor que 1.000.000.000 (el mismo
  límite que acepta la 003). La moneda no cambia: es la del agente (RN-3.4).
- **RN-11.5:** Un agente de Ventas siempre ofrece **al menos un producto** (CA-11).
- **RN-11.6:** Corregir o retirar productos no dispara un nuevo análisis (RN-3.6) y no cambia el tipo sugerido.
- **RN-11.7:** Amplía 004, RN-4.8: un agente Publicado **necesita atención** también cuando es de Ventas y tiene
  posibles duplicados sin resolver, correcciones en conflicto con la documentación (CA-13) o ningún producto ofrecido
  (§6). Sigue publicado y
  respondiendo mientras tanto.
- **RN-11.8:** Mientras una corrección está en conflicto (CA-13), el agente usa el precio **corregido**.

## 6. Casos borde y errores
- El admin corrige un precio mientras el agente se está volviendo a analizar ("Actualizando…") → la corrección se
  guarda y se aplica también al resultado del nuevo análisis.
- Un negocio tiene un solo admin (000, §9), pero el mismo admin puede tener la app abierta en dos teléfonos:
  gana el último cambio guardado y la otra pantalla lo muestra al recargar.
- El admin cambia el agente a Informativo → sus correcciones se conservan; si vuelve a Ventas, siguen aplicándose.
- El admin cambia la moneda del agente (003, CA-21) → los precios corregidos no se convierten: se muestran con la
  moneda nueva, como los demás.
- El admin quita la última fuente Lista y el análisis se borra (003, caso borde) → las correcciones se conservan por
  si el producto vuelve.
- El producto se elimina junto con el agente → sus correcciones también.
- El análisis falla (003, CA-19) → el catálogo sigue mostrando el último análisis bueno con sus correcciones.
- Un nuevo análisis deja solo productos que el admin había retirado → el agente de Ventas no ofrece nada: si está
  Publicado, **necesita atención** (RN-11.7) hasta que el admin vuelva a ofrecer alguno o lo cambie a Informativo.

## 7. Fuera de alcance
- Agregar productos que no estén en la documentación (RN-11.1).
- Editar el nombre, la descripción, los usos o las precauciones de un producto (se corrigen en el documento).
- Inventario, stock y variantes (tallas, colores) → fuera del MVP (000, §9).
- Precios por cantidad, descuentos o promociones.
- Historial de cambios de precio.
- Ver el catálogo como consumidor fuera del chat (005).

## 8. Decisiones de la revisión
Todas las propuestas se aceptaron y ya están incorporadas en la spec:
- **P1 — Qué se edita:** solo el **precio**, y retirar o volver a ofrecer el producto → CA-3 a CA-11, §7. El nombre
  identifica al producto entre análisis (RN-11.2).
- **P2 — La documentación cambia un precio corregido:** se **mantiene la corrección** y se avisa al admin para que
  elija → CA-13, RN-11.8.
- **P3 — Producto retirado en el chat:** el agente dice que **no está disponible**, sin precio → CA-17.
- **P4 — Corrección de un producto que desaparece:** queda **en espera** y se reaplica si vuelve, con aviso para
  descartarla → CA-14.
- **P5 — Duplicados sin resolver:** no bloquean la publicación; el agente Publicado **necesita atención** y en el chat
  no da el precio de ese producto → CA-9, CA-19, RN-11.7.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-08 | Creación. Cubre el pendiente del roadmap de la spec 003 (§8): corrección manual de precios antes de la 007. |
| 2026-12-08 | Preguntas P1 a P5 resueltas e incorporadas (CA-19, RN-11.7 y RN-11.8 nuevos). Spec aprobada. |
| 2026-12-08 | Aclaración al escribir el plan: un análisis que deja solo productos retirados → necesita atención (§6, RN-11.7). |
| 2026-12-08 | Implementación completa (T1–T9). Los 19 CA validados con pruebas automáticas e integración en simulador; la evaluación con Claude real del chat (T10) queda lista para correr. |
| 2026-12-08 | Evaluación con Claude real (T10): 26/26 verificaciones. Spec cerrada. |
