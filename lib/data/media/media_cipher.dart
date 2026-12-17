// RQ-SEC-003 / RQ-BCK-001 / DEC-MED-007 / DEC-MED-008 / DEC-BCK-001
// AES-256-GCM encryption of whole files with a self-describing header.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Thrown when encrypted data is malformed or fails authentication.
/// RQ-SEC-003 / RQ-BCK-001
class MediaCipherException implements Exception {
  const MediaCipherException(this.message);

  final String message;

  // RQ-SEC-003 / RQ-BCK-001
  @override
  String toString() => 'MediaCipherException: $message';
}

/// Encrypts and decrypts byte buffers -- RQ-SEC-003 / DEC-MED-007.
///
/// Format: `"FLM1"` magic (4 bytes) + nonce (12) + ciphertext + MAC (16).
class MediaCipher {
  MediaCipher(List<int> keyBytes)
    : assert(keyBytes.length == keyLength, 'AES-256 requires a 32-byte key'),
      _key = SecretKey(List<int>.unmodifiable(keyBytes));

  /// Key length in bytes (AES-256).
  static const int keyLength = 32;
  static const int nonceLength = 12;
  static const int macLength = 16;

  /// File signature, ASCII "FLM1" (format version 1).
  static const List<int> magic = [0x46, 0x4C, 0x4D, 0x31];

  static const int headerLength = 4 + nonceLength;
  static const int minimumLength = headerLength + macLength;

  static final AesGcm _algorithm = AesGcm.with256bits();

  final SecretKey _key;

  /// Encrypts [clear] with a fresh random nonce.
  /// RQ-SEC-003
  Future<Uint8List> encrypt(List<int> clear) async {
    final box = await _algorithm.encrypt(clear, secretKey: _key);
    final out = BytesBuilder(copy: false)
      ..add(magic)
      ..add(box.nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return out.toBytes();
  }

  /// Decrypts data produced by [encrypt]; throws [MediaCipherException] on a
  /// bad header or a failed authentication (wrong key or tampered data).
  /// RQ-SEC-003
  Future<Uint8List> decrypt(List<int> data) async {
    if (data.length < minimumLength || !_hasMagic(data)) {
      throw const MediaCipherException('not an encrypted media file');
    }
    final nonce = data.sublist(magic.length, headerLength);
    final cipherText = data.sublist(headerLength, data.length - macLength);
    final mac = Mac(data.sublist(data.length - macLength));
    try {
      final clear = await _algorithm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: mac),
        secretKey: _key,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const MediaCipherException('authentication failed');
    }
  }

  /// Returns true when [data] starts with the format signature.
  /// RQ-SEC-003
  static bool isEncrypted(List<int> data) =>
      data.length >= minimumLength && _hasMagic(data);

  // RQ-SEC-003
  static bool _hasMagic(List<int> data) {
    for (var i = 0; i < magic.length; i++) {
      if (data[i] != magic[i]) return false;
    }
    return true;
  }
}
