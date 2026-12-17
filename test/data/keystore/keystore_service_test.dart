// RQ-SEC-001 / RQ-SEC-003 / DEC-MED-008
// Unit tests for KeystoreService.
// Uses a mock FlutterSecureStorage to avoid OS keystore access in unit tests.
// Generated with Claude Code

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:flutins/data/keystore/keystore_service.dart';

import 'keystore_service_test.mocks.dart';

const int _mediaKeyBytes = 32;
const String _storedHex =
    'a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4';

// RQ-SEC-001 / RQ-SEC-003
@GenerateNiceMocks([MockSpec<FlutterSecureStorage>()])
void main() {
  group('KeystoreService -- RQ-SEC-001', () {
    late MockFlutterSecureStorage mockStorage;
    late KeystoreService service;

    setUp(() {
      mockStorage = MockFlutterSecureStorage();
      service = KeystoreService(storage: mockStorage);
    });

    test(
      // Given no key exists in secure storage (first launch)
      // When getOrCreateEncryptionKey is called
      // Then a new 64-character lowercase hex key is stored and returned
      'generates and stores a 256-bit hex key when none exists',
      () async {
        when(
          mockStorage.read(key: anyNamed('key')),
        ).thenAnswer((_) async => null);
        when(
          mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
        ).thenAnswer((_) async {});

        final key = await service.getOrCreateEncryptionKey();

        expect(key.length, 64);
        expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(key), isTrue);
        verify(mockStorage.write(key: anyNamed('key'), value: key)).called(1);
      },
    );

    test(
      // Given an existing key is present in secure storage (subsequent launches)
      // When getOrCreateEncryptionKey is called
      // Then the existing key is returned without writing a new one
      'returns existing key and does not overwrite it',
      () async {
        // 64-char hex string that simulates a stored key
        final storedKey = 'a1b2c3d4' * 8;
        when(
          mockStorage.read(key: anyNamed('key')),
        ).thenAnswer((_) async => storedKey);

        final key = await service.getOrCreateEncryptionKey();

        expect(key, storedKey);
        verifyNever(
          mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
        );
      },
    );

    test(
      // Given no key exists
      // When getOrCreateEncryptionKey is called twice consecutively (simulated)
      // Then each call produces a valid 64-char hex key
      'each generated key is a valid 64-character hex string',
      () async {
        when(
          mockStorage.read(key: anyNamed('key')),
        ).thenAnswer((_) async => null);
        when(
          mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
        ).thenAnswer((_) async {});

        final key1 = await service.getOrCreateEncryptionKey();
        final key2 = await service.getOrCreateEncryptionKey();

        final hexPattern = RegExp(r'^[0-9a-f]{64}$');
        expect(hexPattern.hasMatch(key1), isTrue);
        expect(hexPattern.hasMatch(key2), isTrue);
      },
    );
  });

  group('KeystoreService media key -- RQ-SEC-003 / DEC-MED-008', () {
    late MockFlutterSecureStorage mockStorage;
    late KeystoreService service;

    setUp(() {
      mockStorage = MockFlutterSecureStorage();
      service = KeystoreService(storage: mockStorage);
      when(
        mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
      ).thenAnswer((_) async {});
    });

    test(
      'Given no key stored, When getOrCreateMediaKey, '
      'Then 32 bytes are created under a key distinct from the DB key',
      () async {
        when(
          mockStorage.read(key: anyNamed('key')),
        ).thenAnswer((_) async => null);

        final dbKey = await service.getOrCreateEncryptionKey();
        final mediaKey = await service.getOrCreateMediaKey();

        expect(mediaKey, hasLength(_mediaKeyBytes));
        final writes = verify(
          mockStorage.write(
            key: captureAnyNamed('key'),
            value: captureAnyNamed('value'),
          ),
        ).captured;
        final dbStorageKey = writes[0] as String;
        final mediaStorageKey = writes[2] as String;
        final mediaValue = writes[3] as String;
        expect(writes[1], dbKey);
        expect(mediaStorageKey, isNot(dbStorageKey));
        expect(KeystoreService.hexToBytes(mediaValue), mediaKey);
      },
    );

    test('Given a stored media key, When getOrCreateMediaKey, '
        'Then the stored value is decoded and nothing is written', () async {
      when(
        mockStorage.read(key: anyNamed('key')),
      ).thenAnswer((_) async => _storedHex);

      final mediaKey = await service.getOrCreateMediaKey();

      expect(mediaKey, KeystoreService.hexToBytes(_storedHex));
      verifyNever(
        mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
      );
    });
  });

  group('KeystoreService.hexToBytes -- RQ-SEC-003', () {
    test('Given a hex string, When decoded, Then bytes match', () {
      expect(KeystoreService.hexToBytes('00ff10a5'), [0, 255, 16, 165]);
    });

    test('Given an empty string, When decoded, Then empty list', () {
      expect(KeystoreService.hexToBytes(''), isEmpty);
    });
  });
}
