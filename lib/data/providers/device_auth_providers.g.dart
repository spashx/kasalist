// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$deviceAuthenticatorHash() =>
    r'b8a84a3a0d8ce9db8ca168dd234b1092bdfa1ff9';

/// Device authenticator -- RQ-SEC-005 / DEC-SEC-001.
///
/// Copied from [deviceAuthenticator].
@ProviderFor(deviceAuthenticator)
final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>.internal(
  deviceAuthenticator,
  name: r'deviceAuthenticatorProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$deviceAuthenticatorHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeviceAuthenticatorRef = ProviderRef<DeviceAuthenticator>;
String _$deviceAuthSupportedHash() =>
    r'9792b7149b6c8612a798ba174b1eb1f68af3f82a';

/// Whether device authentication is available -- RQ-SEC-005 / DEC-SEC-004.
///
/// Copied from [deviceAuthSupported].
@ProviderFor(deviceAuthSupported)
final deviceAuthSupportedProvider = FutureProvider<bool>.internal(
  deviceAuthSupported,
  name: r'deviceAuthSupportedProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$deviceAuthSupportedHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeviceAuthSupportedRef = FutureProviderRef<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
