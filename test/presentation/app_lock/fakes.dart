// RQ-SEC-005
// Test doubles for the app lock tests.
// Generated with Claude Code

import 'package:flutins/domain/services/device_authenticator.dart';

// RQ-SEC-005
class FakeDeviceAuthenticator implements DeviceAuthenticator {
  FakeDeviceAuthenticator({this.supported = true, this.succeeds = true});

  bool supported;
  bool succeeds;
  final List<String> reasons = <String>[];

  // RQ-SEC-005
  @override
  Future<bool> isSupported() async => supported;

  // RQ-SEC-005
  @override
  Future<bool> authenticate(String reason) async {
    reasons.add(reason);
    return succeeds;
  }
}
