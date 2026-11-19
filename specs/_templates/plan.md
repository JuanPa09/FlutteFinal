# Plan NNN — <Nombre de la feature>

- **Spec:** [spec.md](./spec.md) (debe estar `Aprobada`)
- **Estado:** Borrador | Aprobado

> Este documento describe CÓMO se implementa la spec. Debe cumplir con `CLAUDE.md`.

## 1. Resumen técnico
<Enfoque en 3–5 frases.>

## 2. Verificación contra la constitución
- [ ] Respeta las capas y reglas de Flutter (§4)
- [ ] Respeta las reglas del backend (§5)
- [ ] Respeta las reglas de LLM/MCP (§6), si aplica
- [ ] Ningún secreto queda en la app

## 3. Modelo de datos
<Entidades/tablas nuevas o modificadas, con sus campos.>

## 4. API (backend)
| Método | Ruta | Rol | Descripción | CA |
|---|---|---|---|---|

## 5. App (Flutter)
- **Pantallas/rutas:**
- **Providers / casos de uso:**
- **Estados de UI:** cargando / vacío / error / éxito

## 6. LLM / MCP (si aplica)
<Prompts, tools, flujo de tool calls.>

## 7. Estrategia de pruebas
| CA | Tipo de prueba | Dónde |
|---|---|---|

## 8. Riesgos y decisiones
- <riesgo> → <mitigación>. Si es una decisión relevante, crear un ADR.
