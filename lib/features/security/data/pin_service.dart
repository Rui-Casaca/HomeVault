import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'secure_storage_service.dart';
import 'security_providers.dart';

/// PIN policy and KDF parameters.
class PinPolicy {
  static const int minLength = 4;
  static const int maxLength = 8;
  static const int saltLength = 16;
  static const int iterations = 120000;
  static const int keyBits = 256;
  static const String kdf = 'pbkdf2-hmac-sha256';
  static const int version = 1;

  /// Failures allowed before a cooldown is enforced.
  static const int maxAttemptsBeforeCooldown = 5;

  /// Cooldown duration applied after [maxAttemptsBeforeCooldown] failures.
  static const Duration cooldown = Duration(seconds: 30);
}

/// Result of an attempt-state query.
class PinAttemptState {
  const PinAttemptState({
    required this.failedCount,
    required this.cooldownRemaining,
  });

  final int failedCount;
  final Duration cooldownRemaining;

  bool get inCooldown => cooldownRemaining > Duration.zero;
}

/// Stores and verifies a salted, PBKDF2-hashed PIN. The plaintext PIN is never
/// written anywhere; only the hash, salt and KDF metadata are persisted in
/// secure storage. Separate from the backup password.
class PinService {
  PinService(this._storage);

  final SecureStorageService _storage;

  static const _kHash = 'pin.hash';
  static const _kSalt = 'pin.salt';
  static const _kKdf = 'pin.kdf';
  static const _kIterations = 'pin.iterations';
  static const _kVersion = 'pin.version';
  static const _kFailedCount = 'pin.failed_count';
  static const _kLastFailedAt = 'pin.last_failed_at';

  /// True only when a *usable* PIN credential exists (both hash and salt
  /// present). Guards against partially-written/corrupt state that could
  /// otherwise lock the user out.
  Future<bool> hasPin() async {
    return await _storage.contains(_kHash) && await _storage.contains(_kSalt);
  }

  bool isValidFormat(String pin) {
    if (pin.length < PinPolicy.minLength || pin.length > PinPolicy.maxLength) {
      return false;
    }
    return RegExp(r'^\d+$').hasMatch(pin);
  }

  Future<void> setPin(String pin) async {
    if (!isValidFormat(pin)) {
      throw ArgumentError('PIN must be ${PinPolicy.minLength}-'
          '${PinPolicy.maxLength} digits.');
    }
    final salt = _randomBytes(PinPolicy.saltLength);
    final hash = await _derive(pin, salt, PinPolicy.iterations);
    await _storage.write(_kSalt, base64Encode(salt));
    await _storage.write(_kHash, base64Encode(hash));
    await _storage.write(_kKdf, PinPolicy.kdf);
    await _storage.write(_kIterations, '${PinPolicy.iterations}');
    await _storage.write(_kVersion, '${PinPolicy.version}');
    await _resetAttempts();
  }

  /// Verifies [pin] against the stored hash using a constant-time comparison.
  /// Does not enforce cooldown; callers should check [attemptState] first.
  Future<bool> verifyPin(String pin) async {
    final storedHash = await _storage.read(_kHash);
    final storedSalt = await _storage.read(_kSalt);
    final iterationsStr = await _storage.read(_kIterations);
    if (storedHash == null || storedSalt == null) return false;
    final iterations =
        int.tryParse(iterationsStr ?? '') ?? PinPolicy.iterations;
    Uint8List saltBytes;
    Uint8List hashBytes;
    try {
      saltBytes = base64Decode(storedSalt);
      hashBytes = base64Decode(storedHash);
    } on FormatException {
      // Corrupt credential: clear it and fail (caller falls back to recovery).
      await clearPin();
      return false;
    }
    final computed = await _derive(pin, saltBytes, iterations);
    final ok = _constantTimeEquals(computed, hashBytes);
    if (ok) {
      await _resetAttempts();
    } else {
      await _recordFailure();
    }
    return ok;
  }

  /// Clears the PIN and all attempt bookkeeping. Used when disabling app lock
  /// or resetting. Never touches inventory data.
  Future<void> clearPin() async {
    for (final key in [
      _kHash,
      _kSalt,
      _kKdf,
      _kIterations,
      _kVersion,
      _kFailedCount,
      _kLastFailedAt,
    ]) {
      await _storage.delete(key);
    }
  }

  Future<PinAttemptState> attemptState() async {
    final count = int.tryParse(await _storage.read(_kFailedCount) ?? '') ?? 0;
    final lastStr = await _storage.read(_kLastFailedAt);
    Duration remaining = Duration.zero;
    if (count >= PinPolicy.maxAttemptsBeforeCooldown && lastStr != null) {
      final last = DateTime.tryParse(lastStr);
      if (last != null) {
        final until = last.add(PinPolicy.cooldown);
        final now = DateTime.now();
        if (now.isBefore(until)) {
          remaining = until.difference(now);
        } else {
          // Cooldown elapsed: reset so the user gets a fresh batch of tries.
          await _resetAttempts();
          return const PinAttemptState(
              failedCount: 0, cooldownRemaining: Duration.zero);
        }
      }
    }
    return PinAttemptState(failedCount: count, cooldownRemaining: remaining);
  }

  Future<void> _recordFailure() async {
    final count =
        (int.tryParse(await _storage.read(_kFailedCount) ?? '') ?? 0) + 1;
    await _storage.write(_kFailedCount, '$count');
    await _storage.write(_kLastFailedAt, DateTime.now().toIso8601String());
  }

  Future<void> _resetAttempts() async {
    await _storage.delete(_kFailedCount);
    await _storage.delete(_kLastFailedAt);
  }

  static Future<Uint8List> _derive(
      String pin, List<int> salt, int iterations) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: PinPolicy.keyBits,
    );
    final key = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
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

final pinServiceProvider = Provider<PinService>(
    (ref) => PinService(ref.watch(secureStorageServiceProvider)));
