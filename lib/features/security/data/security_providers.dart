import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'secure_storage_service.dart';

/// Shared secure storage instance (Android Keystore-backed) for PIN secrets.
final secureStorageServiceProvider =
    Provider<SecureStorageService>((ref) => SecureStorageService());

/// Future secure backup-key persistence seam. Currently a safe no-op that
/// refuses to store keys (Phase 13 does not persist backup keys/passwords).
final secureKeyStorageProvider =
    Provider<SecureKeyStorage>((ref) => const UnsupportedSecureKeyStorage());
