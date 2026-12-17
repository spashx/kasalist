// RQ-SEC-001 / RQ-SEC-003 / DEC-MED-008
// OS keystore adapter -- generates, stores, and retrieves the database
// encryption key using the device OS keystore, transparent to the user.
//
// Android: uses Android Keystore via flutter_secure_storage.
// Windows: uses DPAPI (Data Protection API) via flutter_secure_storage.
// The user is never shown or prompted for this key (RQ-SEC-001).
// v2.0: second, independent key for media encryption (DEC-MED-008).
// Generated with Claude Code (v2.0 changes)

import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages the device-specific, OS-protected database encryption key.
///
/// Usage:
///   final key = await KeystoreService().getOrCreateEncryptionKey();
///
/// The returned key is a 64-character hex string representing 256 bits,
/// suitable for use as a SQLCipher PRAGMA key value (DEC-DAT-002).
/// RQ-SEC-001 / RQ-SEC-003
class KeystoreService {
  KeystoreService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Secure-storage key under which the encryption key is persisted.
  static const String _storageKey = 'flutins_db_encryption_key';

  /// Secure-storage key of the media encryption key (RQ-SEC-003 / DEC-MED-008).
  static const String _mediaStorageKey = 'flutins_media_encryption_key';

  /// Number of random bytes to generate (256 bits = 32 bytes = 64 hex chars).
  static const int _keyByteLength = 32;

  static const int _hexRadix = 16;
  static const int _hexDigitsPerByte = 2;
  static const int _byteRange = 256;

  final FlutterSecureStorage _storage;

  /// Returns the existing encryption key from the OS keystore, or generates,
  /// stores, and returns a new one on first launch -- RQ-SEC-001.
  Future<String> getOrCreateEncryptionKey() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null) return existing;

    final newKey = _generateSecureHexKey();
    await _storage.write(key: _storageKey, value: newKey);
    return newKey;
  }

  /// Returns the 32-byte media encryption key, creating it on first use --
  /// RQ-SEC-003 / DEC-MED-008. Independent from the database key.
  Future<List<int>> getOrCreateMediaKey() async {
    var hex = await _storage.read(key: _mediaStorageKey);
    if (hex == null) {
      hex = _generateSecureHexKey();
      await _storage.write(key: _mediaStorageKey, value: hex);
    }
    return hexToBytes(hex);
  }

  /// Decodes a lowercase hex string into bytes.
  /// RQ-SEC-001 / RQ-SEC-003
  static List<int> hexToBytes(String hex) => [
    for (var i = 0; i < hex.length; i += _hexDigitsPerByte)
      int.parse(hex.substring(i, i + _hexDigitsPerByte), radix: _hexRadix),
  ];

  /// Generates a cryptographically random 256-bit key as a lowercase hex string.
  /// RQ-SEC-001 / RQ-SEC-003
  String _generateSecureHexKey() {
    final rng = Random.secure();
    final bytes = List<int>.generate(
      _keyByteLength,
      (_) => rng.nextInt(_byteRange),
    );
    return bytes
        .map((b) => b.toRadixString(_hexRadix).padLeft(_hexDigitsPerByte, '0'))
        .join();
  }
}
