import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper over the platform secure storage (Android Keystore-backed
/// EncryptedSharedPreferences). Holds only security secrets: the PIN hash,
/// salt, KDF metadata and failed-attempt bookkeeping.
///
/// IMPORTANT: This never stores the backup password or any derived backup key.
/// Backup-key persistence is intentionally deferred (see [SecureKeyStorage]).
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<bool> contains(String key) => _storage.containsKey(key: key);
}

/// Placeholder interface for FUTURE secure backup-key persistence.
///
/// Phase 13 deliberately does NOT persist the backup password or a derived
/// backup key. This interface only documents the seam a later phase would
/// implement (Android Keystore-wrapped key, PIN/biometric-gated) to enable true
/// unattended background backups. All methods throw until that phase is
/// explicitly approved.
abstract class SecureKeyStorage {
  /// Whether a wrapped backup key is currently persisted. Always false today.
  Future<bool> hasBackupKey();

  /// Persist a backup key wrapped by a hardware-backed key. NOT IMPLEMENTED.
  Future<void> storeBackupKey(List<int> key);

  /// Retrieve and unwrap the backup key (PIN/biometric-gated). NOT IMPLEMENTED.
  Future<List<int>> loadBackupKey();

  /// Remove any persisted backup key.
  Future<void> clearBackupKey();
}

/// Safe no-op implementation: refuses to persist keys until the feature is
/// approved and implemented. Kept so the rest of the app can depend on the
/// abstraction without enabling persistence.
class UnsupportedSecureKeyStorage implements SecureKeyStorage {
  const UnsupportedSecureKeyStorage();

  static const String _notApproved =
      'Secure backup-key persistence is not enabled in this version.';

  @override
  Future<bool> hasBackupKey() async => false;

  @override
  Future<void> storeBackupKey(List<int> key) async =>
      throw UnsupportedError(_notApproved);

  @override
  Future<List<int>> loadBackupKey() async =>
      throw UnsupportedError(_notApproved);

  @override
  Future<void> clearBackupKey() async {/* nothing persisted */}
}
