// RQ-SEC-005
// Test doubles for the app lock tests.
// Generated with Claude Code

import 'package:flutins/domain/services/device_authenticator.dart';

class FakeDeviceAuthenticator implements DeviceAuthenticator {
  FakeDeviceAuthenticator({this.supported = true, this.succeeds = true});

  bool supported;
  bool succeeds;
  final List<String> reasons = <String>[];

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate(String reason) async {
    reasons.add(reason);
    return succeeds;
  }
}
