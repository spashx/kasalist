// RQ-SEC-003 / RQ-BCK-001 / DEC-MED-007 / DEC-MED-008
// Unit tests for MediaCipher (AES-256-GCM file format).
// Generated with Claude Code

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/media/media_cipher.dart';

const String _plainText = 'confidential invoice content';
const int _keyFill = 7;
const int _otherKeyFill = 9;
const int _flipMask = 0xFF;

// RQ-SEC-003 / RQ-BCK-001
List<int> _key(int fill) => List<int>.filled(MediaCipher.keyLength, fill);

// RQ-SEC-003 / RQ-BCK-001
void main() {
  final plain = Uint8List.fromList(utf8.encode(_plainText));
  late MediaCipher cipher;

  setUp(() => cipher = MediaCipher(_key(_keyFill)));

  group('MediaCipher round trip -- RQ-SEC-003', () {
    test(
      'Given clear bytes, When encrypted and decrypted, Then equal',
      () async {
        final encrypted = await cipher.encrypt(plain);
        expect(await cipher.decrypt(encrypted), plain);
      },
    );

    test('Given empty bytes, When round tripped, Then empty', () async {
      final encrypted = await cipher.encrypt(const []);
      expect(await cipher.decrypt(encrypted), isEmpty);
    });

    test('Given clear bytes, When encrypted, Then magic and length', () async {
      final encrypted = await cipher.encrypt(plain);
      expect(encrypted.sublist(0, MediaCipher.magic.length), MediaCipher.magic);
      expect(
        encrypted.length,
        plain.length + MediaCipher.headerLength + MediaCipher.macLength,
      );
    });

    test(
      'Given clear bytes, When encrypted, Then plaintext not visible',
      () async {
        final encrypted = await cipher.encrypt(plain);
        expect(
          utf8.decode(encrypted, allowMalformed: true),
          isNot(contains(_plainText)),
        );
      },
    );

    test(
      'Given same input twice, When encrypted, Then outputs differ',
      () async {
        final first = await cipher.encrypt(plain);
        final second = await cipher.encrypt(plain);
        expect(first, isNot(second));
      },
    );
  });

  group('MediaCipher failures -- RQ-SEC-003', () {
    test('Given a wrong key, When decrypted, Then exception', () async {
      final encrypted = await cipher.encrypt(plain);
      final other = MediaCipher(_key(_otherKeyFill));
      expect(
        () => other.decrypt(encrypted),
        throwsA(isA<MediaCipherException>()),
      );
    });

    test('Given a tampered byte, When decrypted, Then exception', () async {
      final encrypted = await cipher.encrypt(plain);
      encrypted[MediaCipher.headerLength] ^= _flipMask;
      expect(
        () => cipher.decrypt(encrypted),
        throwsA(isA<MediaCipherException>()),
      );
    });

    test('Given too short data, When decrypted, Then exception', () {
      expect(
        () => cipher.decrypt(Uint8List(MediaCipher.minimumLength - 1)),
        throwsA(isA<MediaCipherException>()),
      );
    });

    test('Given data without magic, When decrypted, Then exception', () {
      expect(
        () => cipher.decrypt(Uint8List(MediaCipher.minimumLength)),
        throwsA(isA<MediaCipherException>()),
      );
    });

    test('Given an exception, When printed, Then it has the message', () {
      expect(const MediaCipherException('boom').toString(), contains('boom'));
    });
  });

  group('MediaCipher.isEncrypted -- RQ-SEC-003', () {
    test('Given encrypted data, Then true', () async {
      expect(MediaCipher.isEncrypted(await cipher.encrypt(plain)), isTrue);
    });

    test('Given plain data, Then false', () {
      expect(MediaCipher.isEncrypted(plain), isFalse);
    });

    test('Given magic but too short, Then false', () {
      expect(MediaCipher.isEncrypted(MediaCipher.magic), isFalse);
    });

    test('Given long data without magic, Then false', () {
      expect(
        MediaCipher.isEncrypted(Uint8List(MediaCipher.minimumLength + 5)),
        isFalse,
      );
    });
  });
}
