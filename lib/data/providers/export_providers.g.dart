// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$pdfExportServiceHash() => r'9ab3fc8aa27497504ef6ece5d8261089acc393bf';

/// Provides the singleton [PdfExportService] backed by [PdfExportServiceImpl]
/// -- DEC-EXP-003 / RQ-EXP-001; invoices are rasterised by pdfx
/// (RQ-EXP-011 / DEC-EXP-020).
///
/// Copied from [pdfExportService].
@ProviderFor(pdfExportService)
final pdfExportServiceProvider = Provider<PdfExportService>.internal(
  pdfExportService,
  name: r'pdfExportServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pdfExportServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PdfExportServiceRef = ProviderRef<PdfExportService>;
String _$zipExportServiceHash() => r'b0a8206bf75263605a923a4324589bebeb9e99a8';

/// Provides the singleton [ZipExportService] backed by [ZipExportServiceImpl]
/// -- RQ-EXP-002.
///
/// Copied from [zipExportService].
@ProviderFor(zipExportService)
final zipExportServiceProvider = Provider<ZipExportService>.internal(
  zipExportService,
  name: r'zipExportServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$zipExportServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ZipExportServiceRef = ProviderRef<ZipExportService>;
String _$saveLocationServiceHash() =>
    r'e58ce2a398c582cfa5b7486684f4ced71cd889fe';

/// Provides the singleton [SaveLocationService] backed by
/// [SaveLocationServiceImpl] -- DEC-EXP-011 / RQ-EXP-002.
///
/// Copied from [saveLocationService].
@ProviderFor(saveLocationService)
final saveLocationServiceProvider = Provider<SaveLocationService>.internal(
  saveLocationService,
  name: r'saveLocationServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$saveLocationServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SaveLocationServiceRef = ProviderRef<SaveLocationService>;
String _$shareServiceHash() => r'1a8cd360c206f32e5d46d7bc7198acb81463692a';

/// Provides the singleton [ShareService] backed by [ShareServiceImpl]
/// -- RQ-EXP-003.
///
/// Copied from [shareService].
@ProviderFor(shareService)
final shareServiceProvider = Provider<ShareService>.internal(
  shareService,
  name: r'shareServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$shareServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ShareServiceRef = ProviderRef<ShareService>;
String _$documentOpenerHash() => r'2bfb577fc2a6a816d301356751c5f355206a93b5';

/// Opens files with the OS default application -- RQ-DET-003 / DEC-NFR-021.
///
/// Copied from [documentOpener].
@ProviderFor(documentOpener)
final documentOpenerProvider = Provider<DocumentOpener>.internal(
  documentOpener,
  name: r'documentOpenerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$documentOpenerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DocumentOpenerRef = ProviderRef<DocumentOpener>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
