// RQ-SEC-005 / DEC-SEC-001 / D13
// Any plugin failure counts as "not authenticated".
// Generated with Claude Code

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';

import 'package:flutins/data/services/local_auth_device_authenticator.dart';

// RQ-SEC-005
class _ThrowingAuth implements LocalAuthentication {
  // RQ-SEC-005
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw MissingPluginException('no plugin');
}

// RQ-SEC-005
void main() {
  group('LocalAuthDeviceAuthenticator -- RQ-SEC-005 (D13)', () {
    test(
      'Given a missing plugin, When authenticating, Then false (D13)',
      () async {
        final auth = LocalAuthDeviceAuthenticator(_ThrowingAuth());
        expect(await auth.authenticate('why'), isFalse);
        expect(await auth.isSupported(), isFalse);
      },
    );
  });
}
