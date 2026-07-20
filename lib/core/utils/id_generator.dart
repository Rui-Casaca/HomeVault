import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Generates a new random UUID v4 for entity identifiers.
String generateId() => _uuid.v4();
