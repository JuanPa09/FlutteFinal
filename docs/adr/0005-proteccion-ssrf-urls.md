# ADR-0005 — Protección contra SSRF en URLs ingresadas por usuarios

- **Estado:** Aceptado
- **Fecha:** 2026-11-30
- **Origen:** spec 002 (CA-17, RN-2.5). Aplica también a las specs 003 (descarga de páginas) y 010 (MCP externos).

## Contexto
Los admins registran URLs que, a partir de la spec 003, **el servidor descargará**. Sin controles, un admin podría registrar
`http://localhost:5432`, `http://169.254.169.254/` (metadatos de la nube) o una IP de la red interna, y usar nuestro
backend para alcanzar servicios que no son públicos. Este ataque se llama SSRF (*Server-Side Request Forgery*).

## Decisión
Una única política, `UrlSafetyPolicy` (módulo `core/security` del backend), que se usa en **dos momentos**:

1. **Al registrar la URL** (spec 002). Se rechaza si:
   - el esquema no es `http` o `https`, o la URL trae credenciales (`user:pass@`);
   - el host es `localhost`, termina en `.localhost`, `.local`, `.internal`, `.lan` o `.home.arpa`, es un nombre de una sola
     palabra sin punto (como `intranet`), o es una IP literal no pública (incluidas formas como `2130706433` o `0x7f.1`,
     que el parser de URL convierte a `127.0.0.1`);
   - el host resuelve por DNS a alguna IP no pública. Si el DNS falla, se acepta: la existencia de la página se comprueba en la spec 003.
2. **Al descargar** (spec 003) y **al conectar** (spec 010). Se vuelve a resolver y validar el destino **en ese momento**,
   y en cada redirección. Esto cubre el *DNS rebinding*: un dominio que al registrarse apuntaba a una IP pública y después cambia a una privada.

**IP no pública** = loopback, privadas (RFC 1918), link-local (incluye 169.254.169.254), CGNAT (100.64/10), "esta red"
(0/8), multicast, reservadas y documentación, más sus equivalentes IPv6 (`::1`, `fc00::/7`, `fe80::/10`, IPv4 mapeadas).
La clasificación usa `net.BlockList` de Node, sin dependencias externas.

## Consecuencias
- (+) Una sola implementación con tests propios, reutilizada por las specs 002, 003 y 010.
- (+) La validación al descargar evita que el chequeo del registro dé una falsa sensación de seguridad.
- (−) No se pueden usar documentaciones alojadas en redes privadas. Es aceptable: el producto apunta a documentación pública.
