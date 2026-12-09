// CA-6b: las mismas reglas que el servidor (plan 008 §5).

const maxAddressLength = 300;
const maxNoteLength = 300;

/// De 7 a 20 dígitos; se permiten espacios, guiones, paréntesis y un "+" al inicio.
String? validatePhone(String value) {
  final text = value.trim();
  final digits = RegExp(r'\d').allMatches(text).length;
  final valid =
      RegExp(r'^\+?[0-9 ()-]{7,30}$').hasMatch(text) &&
      digits >= 7 &&
      digits <= 20;
  return valid ? null : 'Escribe un teléfono válido (de 7 a 20 dígitos)';
}

String? validateAddress(String value) {
  final text = value.trim();
  if (text.isEmpty) return 'Escribe la dirección de entrega';
  if (text.length > maxAddressLength) {
    return 'La dirección puede tener hasta $maxAddressLength caracteres';
  }
  return null;
}

String? validateNote(String value) => value.trim().length > maxNoteLength
    ? 'La nota puede tener hasta $maxNoteLength caracteres'
    : null;

/// Spec 009 (CA-13): el motivo de cancelación, de 1 a 300 caracteres.
const maxCancelReasonLength = 300;

String? validateCancelReason(String value) {
  final text = value.trim();
  if (text.isEmpty) return 'Escribe el motivo de la cancelación';
  if (text.length > maxCancelReasonLength) {
    return 'El motivo puede tener hasta $maxCancelReasonLength caracteres';
  }
  return null;
}
