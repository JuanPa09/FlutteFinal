import { BlockList, isIP } from 'node:net';

/** Rangos que NO son internet pública (ADR-0005). */
const blocked = new BlockList();

const IPV4_RANGES: [string, number][] = [
  ['0.0.0.0', 8], // "esta red"
  ['10.0.0.0', 8], // privada
  ['100.64.0.0', 10], // CGNAT
  ['127.0.0.0', 8], // loopback
  ['169.254.0.0', 16], // link-local (incluye metadatos de la nube 169.254.169.254)
  ['172.16.0.0', 12], // privada
  ['192.0.0.0', 24], // asignaciones IETF
  ['192.0.2.0', 24], // documentación
  ['192.88.99.0', 24], // relay 6to4
  ['192.168.0.0', 16], // privada
  ['198.18.0.0', 15], // benchmarking
  ['198.51.100.0', 24], // documentación
  ['203.0.113.0', 24], // documentación
  ['224.0.0.0', 4], // multicast
  ['240.0.0.0', 4], // reservada + broadcast
];

const IPV6_RANGES: [string, number][] = [
  ['::', 128], // no especificada
  ['::1', 128], // loopback
  ['100::', 64], // descarte
  ['2001::', 32], // Teredo
  ['2001:db8::', 32], // documentación
  ['2002::', 16], // 6to4 (puede encapsular IPv4 privada)
  ['fc00::', 7], // ULA (privada)
  ['fe80::', 10], // link-local
  ['ff00::', 8], // multicast
];

for (const [net, prefix] of IPV4_RANGES) blocked.addSubnet(net, prefix, 'ipv4');
for (const [net, prefix] of IPV6_RANGES) blocked.addSubnet(net, prefix, 'ipv6');

/** IPv4 encapsulada en ::ffff:a.b.c.d o en 64:ff9b::/96 (NAT64). */
function embeddedIpv4(ipv6: string): string | null {
  const lower = ipv6.toLowerCase();
  const dotted = lower.match(/^(?:::ffff:|64:ff9b::)(\d+\.\d+\.\d+\.\d+)$/);
  if (dotted) return dotted[1];
  const hex = lower.match(
    /^(?:::ffff:|64:ff9b::)([0-9a-f]{1,4}):([0-9a-f]{1,4})$/,
  );
  if (hex) {
    const hi = parseInt(hex[1], 16);
    const lo = parseInt(hex[2], 16);
    return [hi >> 8, hi & 255, lo >> 8, lo & 255].join('.');
  }
  return null;
}

/** `true` solo si la IP es enrutable en internet pública. */
export function isPublicIp(address: string): boolean {
  const ip = address.replace(/^\[|\]$/g, '');
  const version = isIP(ip);
  if (version === 4) return !blocked.check(ip, 'ipv4');
  if (version === 6) {
    const v4 = embeddedIpv4(ip);
    if (v4) return isPublicIp(v4);
    return !blocked.check(ip, 'ipv6');
  }
  return false;
}
