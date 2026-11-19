# ADR-0001 — Stack tecnológico

- **Estado:** Aceptado
- **Fecha:** 2026-11-17

## Contexto
La app debe correr en Android e iOS, usar la API de Claude y exponer un MCP propio. La API key de Claude no puede
estar en el cliente. Claude tiene SDK oficial para TypeScript, pero no para Dart. El SDK oficial de MCP también existe en TypeScript.

## Decisión
- **App:** Flutter (Android + iOS), con Riverpod y Clean Architecture por feature, y `go_router`.
- **Backend:** NestJS (TypeScript). Concentra la API REST, la llamada a Claude y el servidor MCP interno.
- **Persistencia:** PostgreSQL con Prisma como ORM; Docker Compose para el entorno local.
- **Auth:** usuario/contraseña con hash (argon2 o bcrypt) y JWT de acceso de corta duración más un refresh token.
- **Archivos subidos:** disco local del backend en desarrollo, detrás de una interfaz `FileStorage` para poder cambiar a S3 o similar sin tocar el dominio.

## Consecuencias
- (+) Un solo lenguaje en el servidor (TS) con los SDKs oficiales de Claude y MCP.
- (+) Riverpod + capas por feature encaja con SDD: cada spec corresponde a una carpeta `features/<x>`.
- (−) Hay que gestionar despliegue, base de datos y auth por cuenta propia (frente a un BaaS).
- (−) Dos proyectos que mantener (mobile + backend).
