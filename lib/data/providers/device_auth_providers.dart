// RQ-SEC-005 / D-96 / D-99
// Riverpod providers for device authentication.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/device_authenticator.dart';
import '../services/local_auth_device_authenticator.dart';

part 'device_auth_providers.g.dart';

/// Device authenticator -- RQ-SEC-005 / D-96.
@Riverpod(keepAlive: true)
DeviceAuthenticator deviceAuthenticator(Ref ref) =>
    LocalAuthDeviceAuthenticator();

/// Whether device authentication is available -- RQ-SEC-005 / D-99.
@Riverpod(keepAlive: true)
Future<bool> deviceAuthSupported(Ref ref) =>
    ref.watch(deviceAuthenticatorProvider).isSupported();
