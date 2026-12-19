// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'external_file_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sharedFileSourceHash() => r'22a4338091d4c7fdccecfda46d91c33d426033b6';

/// Shared file source: the share intent plugin on Android, none elsewhere;
/// tests override it -- RQ-MED-013 / DEC-MED-013.
///
/// Copied from [sharedFileSource].
@ProviderFor(sharedFileSource)
final sharedFileSourceProvider = Provider<SharedFileSource>.internal(
  sharedFileSource,
  name: r'sharedFileSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sharedFileSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SharedFileSourceRef = ProviderRef<SharedFileSource>;
String _$fileDropSupportedHash() => r'144248f0c16c7d57e0ca52dee7d6c683ac9bec57';

/// Whether files can be dropped onto the item form (Windows only); tests
/// override it -- RQ-MED-014 / DEC-MED-017.
///
/// Copied from [fileDropSupported].
@ProviderFor(fileDropSupported)
final fileDropSupportedProvider = Provider<bool>.internal(
  fileDropSupported,
  name: r'fileDropSupportedProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$fileDropSupportedHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FileDropSupportedRef = ProviderRef<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
