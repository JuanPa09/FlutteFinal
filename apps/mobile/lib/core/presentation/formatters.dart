/// Fecha relativa corta para listas: "hace un momento", "hace 5 min", "hace 3 h",
/// "ayer", o la fecha "30/11/2026" si es más antigua.
String formatRelativeDate(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final local = date.toLocal();
  final diff = reference.difference(local);

  if (diff.inMinutes < 1) return 'hace un momento';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24 && local.day == reference.day) {
    return 'hace ${diff.inHours} h';
  }
  final yesterday = reference.subtract(const Duration(days: 1));
  if (local.year == yesterday.year &&
      local.month == yesterday.month &&
      local.day == yesterday.day) {
    return 'ayer';
  }
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year}';
}

/// "Sin fuentes", "1 fuente", "3 fuentes".
String formatSourceCount(int count) => switch (count) {
  0 => 'Sin fuentes',
  1 => '1 fuente',
  _ => '$count fuentes',
};
