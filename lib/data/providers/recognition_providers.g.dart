// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognition_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$textRecognitionServiceHash() =>
    r'7fdfa5d50a4a5eb7e6eb1b25fd8c237bfb6f01e8';

/// Text recognition service: ML Kit on Android, unavailable elsewhere --
/// RQ-OCR-007 / DEC-OCR-003.
///
/// Copied from [textRecognitionService].
@ProviderFor(textRecognitionService)
final textRecognitionServiceProvider =
    Provider<TextRecognitionService>.internal(
      textRecognitionService,
      name: r'textRecognitionServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$textRecognitionServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TextRecognitionServiceRef = ProviderRef<TextRecognitionService>;
String _$barcodeReadingServiceHash() =>
    r'e0a8e4b1d40077ee16e2dbfeb101e33b1be264a8';

/// Barcode reading service: ML Kit on Android, unavailable elsewhere --
/// RQ-OCR-003 / RQ-OCR-007 / DEC-OCR-003.
///
/// Copied from [barcodeReadingService].
@ProviderFor(barcodeReadingService)
final barcodeReadingServiceProvider = Provider<BarcodeReadingService>.internal(
  barcodeReadingService,
  name: r'barcodeReadingServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$barcodeReadingServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BarcodeReadingServiceRef = ProviderRef<BarcodeReadingService>;
String _$recognitionLanguagesHash() =>
    r'62141284603b7c2edd2f1e94d74e394bfb53ddc3';

/// Registered recognition languages, read by the settings screen and the
/// review; tests override it -- RQ-OCR-012 / DEC-OCR-009.
///
/// Copied from [recognitionLanguages].
@ProviderFor(recognitionLanguages)
final recognitionLanguagesProvider = Provider<RecognitionLanguages>.internal(
  recognitionLanguages,
  name: r'recognitionLanguagesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recognitionLanguagesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecognitionLanguagesRef = ProviderRef<RecognitionLanguages>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
