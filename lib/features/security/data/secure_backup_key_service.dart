import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backup/data/backup_encryption_service.dart';
import 'secure_storage_service.dart';
import 'security_providers.dart';

/// Outcome of trying to load/unwrap the stored backup key.
enum BackupKeyLoadStatus {
  /// No key is stored.
  absent,

  /// Key loaded and its integrity sentinel verified.
  ok,

  /// A key is stored but it could not be read/verified (corrupt / Keystore
  /// reset / device-credential change). Caller should treat as unusable and may
  /// offer the user to re-store the key.
  unusable,
}

/// Encryption material recovered from the stored backup key. Holds the raw
/// 256-bit key and the salt that produced it, so a backup encrypted with it
/// stays decryptable with the ORIGINAL backup password (the salt is embedded in
/// the container, see [BackupEncryptionService.encryptWithKey]).
///
/// IMPORTANT: instances live only in memory for the duration of an operation.
/// Never logged, never serialized.
class BackupKeyMaterial {
  const BackupKeyMaterial({required this.keyBytes, required this.salt});

  final List<int> keyBytes;
  final List<int> salt;
}

/// Result of a load attempt.
class BackupKeyLoadResult {
  const BackupKeyLoadResult(this.status, [this.material]);

  final BackupKeyLoadStatus status;
  final BackupKeyMaterial? material;
}

/// Persists a backup ENCRYPTION KEY (never the password) so automatic/background
/// jobs can produce encrypted backups unattended.
///
/// Security model (HomeVault is a personal/family app):
///   user password --PBKDF2--> 256-bit key --stored via flutter_secure_storage-->
///   at rest the value is encrypted by an Android Keystore (hardware-backed
///   where available) AES-GCM master key.
///
/// flutter_secure_storage IS the Android Keystore "wrapping" layer here: on
/// Android it encrypts each stored value at rest with an AES key that lives in
/// the Android Keystore (hardware-backed / StrongBox where the device supports
/// it) and never leaves it. We therefore get Keystore-backed key wrapping
/// without fragile custom JNI/Keystore code.
///
/// Note: because the wrapping key is bound to THIS device's Keystore, the stored
/// value is meaningless if copied to another device or restored via Android Auto
/// Backup; in that case [load] returns `unusable` and the user simply re-stores
/// the key. The app disables Android Auto Backup so this state is not reachable
/// through cloud restore.
///
/// What is stored:
///   - wrapped_key: base64 of the PBKDF2-derived key (encrypted at rest)
///   - salt:        base64 of the salt used to derive it (NOT secret)
///   - sentinel:    AES-GCM(key, known-constant) used to verify the key on load
///                  without needing the password
///   - metadata:    kdf algo, iterations, version, created_at, allow_background
///
/// What is NEVER stored: the password, or any plaintext (unencrypted) key.
class SecureBackupKeyService {
  SecureBackupKeyService(this._storage);

  final SecureStorageService _storage;

  static const _kWrappedKey = 'backupkey.wrapped';
  static const _kSalt = 'backupkey.salt';
  static const _kSentinel = 'backupkey.sentinel';
  static const _kKdf = 'backupkey.kdf';
  static const _kIterations = 'backupkey.iterations';
  static const _kVersion = 'backupkey.version';
  static const _kCreatedAt = 'backupkey.created_at';
  static const _kAllowBackground = 'backupkey.allow_background';

  static const String _kdfName = 'pbkdf2-hmac-sha256';
  static const int _version = 1;

  /// Known plaintext encrypted under the key as an integrity check. Verifying it
  /// proves the stored key is intact without leaking it (AES-GCM is not broken
  /// by known-plaintext) and without the password.
  static const List<int> _sentinelPlain = [
    0x48, 0x56, 0x4B, 0x45, 0x59, 0x4F, 0x4B, 0x31 // 'HVKEYOK1'
  ];

  /// True when a usable key credential exists (both key and salt present).
  /// Secure-storage platform failures are treated as "no usable key" so callers
  /// fail closed rather than crash.
  Future<bool> hasKey() async {
    try {
      return await _storage.contains(_kWrappedKey) &&
          await _storage.contains(_kSalt);
    } catch (_) {
      return false;
    }
  }

  /// Whether the stored key is allowed to be used by background jobs. Defaults
  /// to false (fail-closed): the user must explicitly opt in.
  Future<bool> isBackgroundAllowed() async {
    try {
      final v = await _storage.read(_kAllowBackground);
      return v == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> setBackgroundAllowed(bool value) async {
    if (!await hasKey()) return;
    await _storage.write(_kAllowBackground, value ? 'true' : 'false');
  }

  /// Derives a key from [password] with the SAME PBKDF2 config the backup
  /// encryption uses and persists it (wrapped at rest). The password is used
  /// only transiently here and never stored.
  ///
  /// [allowBackground] sets the initial background-use permission.
  Future<void> storeFromPassword(
    String password, {
    bool allowBackground = false,
  }) async {
    if (password.isEmpty) {
      throw ArgumentError('Backup password must not be empty.');
    }
    final salt = _randomBytes(BackupEncryptionService.saltLength);
    final keyBytes = await _derive(password, salt);
    final sentinel = await _makeSentinel(keyBytes);

    await _storage.write(_kSalt, base64Encode(salt));
    await _storage.write(_kSentinel, sentinel);
    await _storage.write(_kKdf, _kdfName);
    await _storage.write(
        _kIterations, '${BackupEncryptionService.pbkdf2Iterations}');
    await _storage.write(_kVersion, '$_version');
    await _storage.write(_kCreatedAt, DateTime.now().toIso8601String());
    await _storage.write(_kAllowBackground, allowBackground ? 'true' : 'false');
    // Write the key LAST so a partial failure never leaves a key without salt.
    await _storage.write(_kWrappedKey, base64Encode(keyBytes));
  }

  /// Loads and verifies the stored key material. Never throws for the common
  /// failure modes (corruption, Keystore reset, secure-storage platform errors);
  /// returns a status the caller can act on safely.
  Future<BackupKeyLoadResult> load() async {
    try {
      final wrapped = await _storage.read(_kWrappedKey);
      final saltStr = await _storage.read(_kSalt);
      if (wrapped == null || saltStr == null) {
        return const BackupKeyLoadResult(BackupKeyLoadStatus.absent);
      }
      List<int> keyBytes;
      List<int> salt;
      try {
        keyBytes = base64Decode(wrapped);
        salt = base64Decode(saltStr);
      } on FormatException {
        return const BackupKeyLoadResult(BackupKeyLoadStatus.unusable);
      }
      // Structural validation: a key we wrote is always 32 bytes with a salt of
      // the expected length. Anything else means corruption/tampering -> refuse
      // rather than risk producing an undecryptable backup.
      if (keyBytes.length != 32 ||
          salt.length != BackupEncryptionService.saltLength) {
        return const BackupKeyLoadResult(BackupKeyLoadStatus.unusable);
      }
      // Version 1 always writes a sentinel; its ABSENCE indicates corruption or a
      // partially-cleared credential, so require it.
      final sentinel = await _storage.read(_kSentinel);
      if (sentinel == null || !await _verifySentinel(keyBytes, sentinel)) {
        return const BackupKeyLoadResult(BackupKeyLoadStatus.unusable);
      }
      return BackupKeyLoadResult(
        BackupKeyLoadStatus.ok,
        BackupKeyMaterial(keyBytes: keyBytes, salt: salt),
      );
    } catch (_) {
      // Secure-storage / platform exception: cannot read the key -> unusable.
      return const BackupKeyLoadResult(BackupKeyLoadStatus.unusable);
    }
  }

  /// Removes all stored key material. Never touches inventory data or PIN.
  Future<void> clear() async {
    for (final k in [
      _kWrappedKey,
      _kSalt,
      _kSentinel,
      _kKdf,
      _kIterations,
      _kVersion,
      _kCreatedAt,
      _kAllowBackground,
    ]) {
      await _storage.delete(k);
    }
  }

  /// Non-sensitive metadata for the settings UI.
  Future<DateTime?> createdAt() async {
    try {
      final s = await _storage.read(_kCreatedAt);
      return s == null ? null : DateTime.tryParse(s);
    } catch (_) {
      return null;
    }
  }

  Future<String> _makeSentinel(List<int> keyBytes) async {
    final aes = AesGcm.with256bits();
    final box = await aes.encrypt(
      _sentinelPlain,
      secretKey: SecretKey(keyBytes),
    );
    return jsonEncode({
      'n': base64Encode(box.nonce),
      'm': base64Encode(box.mac.bytes),
      'c': base64Encode(box.cipherText),
    });
  }

  Future<bool> _verifySentinel(List<int> keyBytes, String sentinel) async {
    try {
      final map = jsonDecode(sentinel) as Map<String, dynamic>;
      final box = SecretBox(
        base64Decode(map['c'] as String),
        nonce: base64Decode(map['n'] as String),
        mac: Mac(base64Decode(map['m'] as String)),
      );
      final clear =
          await AesGcm.with256bits().decrypt(box, secretKey: SecretKey(keyBytes));
      if (clear.length != _sentinelPlain.length) return false;
      for (var i = 0; i < clear.length; i++) {
        if (clear[i] != _sentinelPlain[i]) return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<Uint8List> _derive(String password, List<int> salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: BackupEncryptionService.pbkdf2Iterations,
      bits: 256,
    );
    final key = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  static Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = rng.nextInt(256);
    }
    return out;
  }
}

final secureBackupKeyServiceProvider = Provider<SecureBackupKeyService>(
  (ref) => SecureBackupKeyService(ref.watch(secureStorageServiceProvider)),
);
