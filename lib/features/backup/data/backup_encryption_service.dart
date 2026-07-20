import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Thrown when a backup cannot be decrypted: wrong password or corrupted file.
class WrongPasswordException implements Exception {
  const WrongPasswordException([this.message =
      'Incorrect password or the backup file is corrupted.']);
  final String message;

  @override
  String toString() => message;
}

/// Thrown when the file is not a recognizable HomeVault backup container.
class InvalidBackupFileException implements Exception {
  const InvalidBackupFileException([this.message =
      'This file is not a valid HomeVault backup.']);
  final String message;

  @override
  String toString() => message;
}

/// Authenticated, password-based encryption for HomeVault backups.
///
/// Container layout (all integers are single unsigned bytes):
///   magic[4] = 'HVB1'
///   version[1]
///   saltLen[1] salt[saltLen]
///   nonceLen[1] nonce[nonceLen]
///   macLen[1] mac[macLen]
///   cipherText[...]
///
/// Algorithm: AES-GCM-256 with a key derived via PBKDF2-HMAC-SHA256.
/// AES-GCM is authenticated, so a wrong password fails the MAC check and is
/// reported gracefully without producing partial/garbage output.
class BackupEncryptionService {
  static const List<int> _magic = [0x48, 0x56, 0x42, 0x31]; // 'HVB1'
  static const int _version = 1;
  static const int _saltLength = 16;
  static const int _pbkdf2Iterations = 100000;

  /// PBKDF2 parameters, exposed so the secure-key service derives keys with the
  /// exact same configuration the password path uses (keeps restore compatible).
  static int get pbkdf2Iterations => _pbkdf2Iterations;
  static int get saltLength => _saltLength;

  /// Encrypts [plain] using [password], returning the full container bytes.
  Future<Uint8List> encrypt(Uint8List plain, String password) {
    final salt = _randomBytes(_saltLength);
    return Isolate.run(
        () => _encryptSync(plain, password, salt, _pbkdf2Iterations));
  }

  /// Encrypts [plain] with a pre-derived 256-bit [keyBytes] and the [salt] that
  /// produced it, returning a container in the SAME format [encrypt] produces.
  ///
  /// Because the salt is embedded in the container header, a backup created
  /// this way is later decryptable with the ORIGINAL password via [decrypt]
  /// (the password path re-derives the identical key from password + salt).
  /// This lets background/automatic jobs encrypt using a stored key WITHOUT
  /// ever holding or storing the password.
  Future<Uint8List> encryptWithKey(
    Uint8List plain,
    List<int> keyBytes,
    List<int> salt,
  ) {
    final keyCopy = List<int>.from(keyBytes);
    final saltCopy = List<int>.from(salt);
    return Isolate.run(() => _encryptWithKeySync(plain, keyCopy, saltCopy));
  }

  static Future<Uint8List> _encryptWithKeySync(
    Uint8List plain,
    List<int> keyBytes,
    List<int> salt,
  ) async {
    final secretKey = SecretKey(keyBytes);
    final aes = AesGcm.with256bits();
    final box = await aes.encrypt(plain, secretKey: secretKey);
    return _frame(salt, box);
  }

  /// Decrypts a HomeVault container produced by [encrypt].
  ///
  /// Throws [InvalidBackupFileException] for a malformed header and
  /// [WrongPasswordException] when authentication fails.
  Future<Uint8List> decrypt(Uint8List container, String password) {
    final parsed = _parse(container); // validates header on the main isolate
    return Isolate.run(
        () => _decryptSync(parsed, password, _pbkdf2Iterations));
  }

  static _ParsedContainer _parse(Uint8List bytes) {
    try {
      var offset = 0;
      for (var i = 0; i < _magic.length; i++) {
        if (bytes[offset++] != _magic[i]) {
          throw const InvalidBackupFileException();
        }
      }
      final version = bytes[offset++];
      if (version != _version) {
        throw const InvalidBackupFileException(
            'Unsupported backup format version.');
      }
      final saltLen = bytes[offset++];
      final salt = bytes.sublist(offset, offset + saltLen);
      offset += saltLen;
      final nonceLen = bytes[offset++];
      final nonce = bytes.sublist(offset, offset + nonceLen);
      offset += nonceLen;
      final macLen = bytes[offset++];
      final mac = bytes.sublist(offset, offset + macLen);
      offset += macLen;
      final cipherText = bytes.sublist(offset);
      return _ParsedContainer(
        salt: salt,
        nonce: nonce,
        mac: mac,
        cipherText: cipherText,
      );
    } on InvalidBackupFileException {
      rethrow;
    } catch (_) {
      throw const InvalidBackupFileException();
    }
  }

  static Future<Uint8List> _encryptSync(
    Uint8List plain,
    String password,
    List<int> salt,
    int iterations,
  ) async {
    final secretKey = await _deriveKey(password, salt, iterations);
    final aes = AesGcm.with256bits();
    final box = await aes.encrypt(plain, secretKey: secretKey);
    return _frame(salt, box);
  }

  /// Serializes [salt] and an AES-GCM [box] into the HomeVault container bytes.
  static Uint8List _frame(List<int> salt, SecretBox box) {
    final builder = BytesBuilder();
    builder.add(_magic);
    builder.addByte(_version);
    builder.addByte(salt.length);
    builder.add(salt);
    builder.addByte(box.nonce.length);
    builder.add(box.nonce);
    builder.addByte(box.mac.bytes.length);
    builder.add(box.mac.bytes);
    builder.add(box.cipherText);
    return builder.toBytes();
  }

  static Future<Uint8List> _decryptSync(
    _ParsedContainer parsed,
    String password,
    int iterations,
  ) async {
    final secretKey = await _deriveKey(password, parsed.salt, iterations);
    final aes = AesGcm.with256bits();
    final box = SecretBox(
      parsed.cipherText,
      nonce: parsed.nonce,
      mac: Mac(parsed.mac),
    );
    try {
      final clear = await aes.decrypt(box, secretKey: secretKey);
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const WrongPasswordException();
    }
  }

  static Future<SecretKey> _deriveKey(
    String password,
    List<int> salt,
    int iterations,
  ) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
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

class _ParsedContainer {
  const _ParsedContainer({
    required this.salt,
    required this.nonce,
    required this.mac,
    required this.cipherText,
  });

  final List<int> salt;
  final List<int> nonce;
  final List<int> mac;
  final List<int> cipherText;
}
