/// Reglas de los formularios de agentes (RN-2.3, CA-16, CA-17).
///
/// Dan respuesta inmediata con las mismas reglas que el servidor. El servidor es la
/// autoridad: por ejemplo, solo él resuelve el DNS para la protección anti-SSRF (ADR-0005).
abstract final class AgentValidators {
  static const invalidUrlMessage = 'Ingresa una URL válida (https://…)';
  static const urlNotAllowedMessage = 'Esta dirección no está permitida';

  static const _localSuffixes = [
    '.localhost',
    '.local',
    '.internal',
    '.lan',
    '.home.arpa',
  ];

  /// RN-2.3
  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'El nombre es obligatorio';
    if (name.length < 3 || name.length > 60) {
      return 'El nombre debe tener entre 3 y 60 caracteres';
    }
    return null;
  }

  /// RN-2.3
  static String? description(String? value) {
    if ((value?.trim().length ?? 0) > 300) {
      return 'La descripción puede tener hasta 300 caracteres';
    }
    return null;
  }

  /// CA-16 y CA-17 (comprobaciones que no requieren red).
  static String? url(String? value) {
    final text = value?.trim() ?? '';
    final uri = Uri.tryParse(text);
    if (text.isEmpty ||
        text.length > 2048 ||
        uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return invalidUrlMessage;
    }
    if (uri.userInfo.isNotEmpty || _isLocalHost(uri.host.toLowerCase())) {
      return urlNotAllowedMessage;
    }
    return null;
  }

  static bool _isLocalHost(String host) {
    final bare = host.replaceAll(RegExp(r'^\[|\]$'), '');
    if (bare.contains(':')) return _isPrivateIpv6(bare);
    final ipv4 = _parseIpv4(bare);
    if (ipv4 != null) return _isPrivateIpv4(ipv4);
    return bare == 'localhost' ||
        _localSuffixes.any(bare.endsWith) ||
        !bare.contains('.');
  }

  static List<int>? _parseIpv4(String host) {
    final parts = host.split('.');
    if (parts.length != 4) return null;
    final octets = parts.map(int.tryParse).toList();
    if (octets.any((o) => o == null || o < 0 || o > 255)) return null;
    return octets.cast<int>();
  }

  static bool _isPrivateIpv4(List<int> ip) {
    final [a, b, _, _] = ip;
    return a == 0 ||
        a == 10 ||
        a == 127 ||
        a >= 224 ||
        (a == 100 && b >= 64 && b <= 127) ||
        (a == 169 && b == 254) ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 168);
  }

  static bool _isPrivateIpv6(String ip) {
    final lower = ip.toLowerCase();
    return lower == '::1' ||
        lower == '::' ||
        lower.startsWith('fc') ||
        lower.startsWith('fd') ||
        lower.startsWith('fe80') ||
        lower.startsWith('::ffff:');
  }
}
