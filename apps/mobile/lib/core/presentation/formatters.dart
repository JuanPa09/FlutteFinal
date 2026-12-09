import 'package:intl/intl.dart';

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

/// Tamaño de archivo legible con coma decimal: "512 B", "2,0 KB", "1,5 MB".
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${_decimal(kb)} KB';
  return '${_decimal(kb / 1024)} MB';
}

String _decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

/// Fecha completa: "30/11/2026".
String formatDate(DateTime date) {
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year}';
}

/// Fecha y hora local: "08/12/2026 16:05" (spec 009, historial de estados).
String formatDateTime(DateTime date) {
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${formatDate(local)} ${two(local.hour)}:${two(local.minute)}';
}

final _priceNumber = NumberFormat('#,##0.00', 'es');

/// Precio con su moneda: "Q 1.250,50", "\$ 10,00". Sin moneda, solo el número.
/// [price] llega como texto con 2 decimales desde el backend (sin pérdida de precisión).
String formatPrice(String price, String? currency) {
  final value = double.tryParse(price);
  final number = value == null ? price : _priceNumber.format(value);
  if (currency == null) return number;
  final symbol = NumberFormat.simpleCurrency(name: currency).currencySymbol;
  return '$symbol $number';
}
