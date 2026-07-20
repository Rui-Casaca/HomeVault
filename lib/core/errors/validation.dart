/// Thrown when user input fails business validation.
class ValidationException implements Exception {
  ValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Validates and normalizes a required name field.
String requireName(String? raw) {
  final value = (raw ?? '').trim();
  if (value.isEmpty) {
    throw ValidationException('Name is required.');
  }
  return value;
}

String? trimmedOrNull(String? raw) {
  final value = (raw ?? '').trim();
  return value.isEmpty ? null : value;
}
