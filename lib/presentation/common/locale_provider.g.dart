// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$localeHash() => r'155bdc9fe06afc1ddd58e4aac44c90f2403ff363';

/// Locale forced by the user, or `null` to follow the OS -- RQ-LNG-001.
///
/// When the OS language is unsupported, MaterialApp falls back to the first
/// supported locale (English), as required by RQ-LNG-001.
///
/// Copied from [locale].
@ProviderFor(locale)
final localeProvider = Provider<Locale?>.internal(
  locale,
  name: r'localeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$localeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocaleRef = ProviderRef<Locale?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
