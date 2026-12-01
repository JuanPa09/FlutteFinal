import 'package:flutter/widgets.dart';

/// Identidad visual de un agente sin imagen (spec 004, CA-10). Funciones puras.

/// Colores de fondo para las iniciales. Todos tienen contraste ≥ 4,5:1 con texto
/// blanco, en tema claro y oscuro.
const avatarPalette = <Color>[
  Color(0xFF1565C0), // azul
  Color(0xFF00695C), // verde azulado
  Color(0xFF2E7D32), // verde
  Color(0xFF6A1B9A), // morado
  Color(0xFF283593), // índigo
  Color(0xFF5D4037), // café
  Color(0xFFBF360C), // naranja oscuro
  Color(0xFFAD1457), // rosa
];

/// Hasta dos iniciales: la primera letra de las dos primeras palabras.
/// Respeta letras compuestas y emojis ("Ñandú" → "Ñ", "😀 Tienda" → "😀T").
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
}

/// Mismo nombre → mismo color, en cualquier dispositivo y sesión.
int avatarColorIndex(String name) {
  final key = name.trim().toLowerCase();
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash % avatarPalette.length;
}

Color avatarColorOf(String name) => avatarPalette[avatarColorIndex(name)];
