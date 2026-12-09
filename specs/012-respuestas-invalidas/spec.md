# Spec 012 — Protección contra respuestas inválidas del modelo

- **Estado:** Borrador
- **Depende de:** 006 (Implementada), 007 (Implementada), 008 (Implementada)
- **Última actualización:** 2026-12-09

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
En la evaluación de la 008, Claude respondió dos veces, en lugar de una respuesta, solo con el texto
`antml:reasoning_effort=5`: una **marca de control interna** del modelo que nunca debería llegar al usuario. Pasó en 2
de 4 intentos en minutos cercanos. No se reprodujo en 31 intentos posteriores y no depende de nuestra configuración
(validación de la 008, §6).

Es raro, pero si pasa en producción el consumidor ve un texto sin sentido como respuesta del agente. Además, esa
respuesta queda guardada y vuelve al modelo como parte de la conversación en los turnos siguientes.

Esta feature hace que **el consumidor nunca vea esas marcas**. Si la respuesta solo traía basura, el sistema la trata
como una respuesta fallida y la recupera.

## 2. Actores
- **Consumidor:** recibe respuestas limpias. Si algo falla, ve el error de siempre con "Reintentar" (006, CA-7).
- **Admin:** lo mismo en la conversación de prueba (006, CA-25).
- **Sistema:** detecta y quita las marcas, decide si la respuesta sirve y deja registro de cada caso.

## 3. Historias de usuario
- **HU-1:** Como consumidor, quiero que el agente nunca me muestre texto interno sin sentido.
- **HU-2:** Como consumidor, si la respuesta salió mal, quiero que se recupere sola o poder reintentarla.
- **HU-3:** Como responsable del producto, quiero saber cuántas veces pasa, para decidir si hace falta algo más.

## 4. Criterios de aceptación (formato EARS)

### Limpiar
- **CA-1:** EL SISTEMA DEBE quitar de la respuesta toda **marca de control interna** del modelo (RN-12.1) **antes de
  que llegue a la app**, también mientras la respuesta se muestra progresivamente: el consumidor no debe verla **ni por
  un momento**. [NECESITA ACLARACIÓN P1]
- **CA-2:** SI la respuesta tiene texto válido además de marcas, ENTONCES EL SISTEMA DEBE mostrar y guardar solo el
  texto válido, sin espacios ni líneas vacías sobrantes donde estaba la marca.
- **CA-3:** El texto que se **guarda** en la conversación y el que **vuelve al modelo** en los turnos siguientes
  (006, RN-6.5) DEBEN ser el texto limpio.

### Respuestas que solo traen basura
- **CA-4:** SI después de limpiar la respuesta **no queda texto** (y el agente tampoco armó una propuesta de pedido),
  ENTONCES EL SISTEMA DEBE **volver a pedir la respuesta automáticamente una vez**, sin que el consumidor haga nada. El
  consumidor solo ve que el agente sigue escribiendo. [NECESITA ACLARACIÓN P2]
- **CA-5:** SI el reintento también sale vacío, ENTONCES la respuesta DEBE **fallar** como cualquier respuesta fallida
  (006, CA-7): el motivo ("El agente no pudo responder. Intenta de nuevo.") y **"Reintentar"**. No se guarda (RN-6.7) y
  no cuenta para el límite diario (RN-6.4).
- **CA-6:** Un reintento automático NO DEBE duplicar efectos: si en el primer intento el agente consultó herramientas
  (007) o armó una propuesta (008), el resultado DEBE ser el mismo que si hubiera respondido bien a la primera. Nunca dos
  propuestas para el mismo mensaje.
- **CA-7:** SI el consumidor detiene la respuesta (006, CA-5) mientras el sistema reintenta, ENTONCES se detiene como
  siempre: lo que ya se mostró, limpio, queda como "Respuesta detenida". Si no se mostró nada, no se guarda.

### Registro
- **CA-8:** CADA VEZ que el sistema quita una marca o descarta una respuesta, DEBE dejar un **registro** con el agente,
  la marca encontrada, si se reintentó y cómo terminó. El registro NO DEBE incluir el texto del consumidor (privacidad,
  RNF-3). [NECESITA ACLARACIÓN P3]

### Alcance
- **CA-9:** Todo esto DEBE aplicar igual en el chat del consumidor y en la conversación de prueba del admin.

## 5. Reglas de negocio
- **RN-12.1:** Una **marca de control interna** es un texto con el prefijo `antml:` en alguna de estas formas:
  `antml:nombre` o `antml:nombre=valor` (como la que se vio, `antml:reasoning_effort=5`), y las etiquetas
  `<…>` y `</…>`. La lista de formas es cerrada y se amplía en esta spec si aparecen otras. Un texto normal
  que solo se parezca NO es una marca: "antml" dentro de otra palabra, un signo `<` común ("menos de Q50", "a < b") o
  una etiqueta sin ese prefijo.
- **RN-12.2:** A lo sumo **un** reintento automático por respuesta, para acotar el costo y la espera.
- **RN-12.3:** Limpiar no cambia el sentido de la respuesta: solo quita las marcas. El sistema no reescribe ni resume
  lo que dijo el agente.

## 6. Casos borde y errores
- La marca llega partida entre dos fragmentos ("ant" + "ml:reasoning…") → igual se quita y no se ve ni por un momento
  (CA-1).
- Un texto que empieza como una marca pero no lo es ("antml" seguido de algo que no tiene la forma) → se muestra como
  texto normal, con una demora mínima.
- La documentación o el consumidor escriben literalmente `antml:…` y el agente lo cita → se quita igual. Es preferible a
  mostrar una marca real; queda en el registro.
- La respuesta tiene solo espacios o saltos de línea, sin marcas → se trata igual que una respuesta vacía (CA-4, CA-5).
- El agente armó una propuesta (008) y su texto salió vacío → la propuesta se muestra y la respuesta cuenta como válida
  (la tarjeta es la respuesta). No se reintenta.
- El reintento automático choca con el límite de consultas a herramientas (007, CA-10) → sigue las mismas reglas que
  cualquier respuesta.

## 7. Fuera de alcance
- Otros tipos de "mala respuesta": información incorrecta, idioma equivocado o respuestas cortadas. Eso lo cubren el
  prompt y la evaluación (006, 007, 008).
- La ingesta (003): el análisis ya valida su resultado con un formato estricto y falla si no lo cumple.
- Alertas automáticas (correo, panel): en el MVP basta el registro.
- Corregir mensajes ya guardados antes de esta feature.

## 8. Preguntas abiertas
- [NECESITA ACLARACIÓN] **P1 — Qué se descarta.** *Propuesta:* quitar solo las marcas y conservar el resto del texto
  (CA-2). Si no queda nada, se reintenta (CA-4). La alternativa es más estricta: descartar entera cualquier respuesta
  que traiga una marca, aunque tenga texto válido.
- [NECESITA ACLARACIÓN] **P2 — Reintento automático.** *Propuesta:* **uno**, invisible para el consumidor (CA-4). Las
  alternativas son no reintentar (falla directo y el consumidor toca "Reintentar") o permitir dos.
- [NECESITA ACLARACIÓN] **P3 — Registro.** *Propuesta:* un registro en los logs del servidor por cada caso (CA-8),
  sin el texto del consumidor. La alternativa es además guardar un contador en la base para consultarlo después.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-09 | Creación, a partir del hallazgo de la evaluación de la 008. |
