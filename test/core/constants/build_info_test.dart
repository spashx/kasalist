// RQ-NFR-009 / RQ-ABT-001 / TASK-NFR-017
// Unit tests for BuildInfo: About dialog version label with the build commit.
// Generated with Claude Code

import 'package:flutins/core/constants/build_info.dart';
import 'package:flutter_test/flutter_test.dart';

// RQ-NFR-009 / RQ-ABT-001
void main() {
  group('BuildInfo.versionLabel -- RQ-NFR-009 / RQ-ABT-001', () {
    test('Given version 3.1.0, build 5 and a full commit, When labelled, '
        'Then it reads "3.1.0+5 (a65ab3e)"', () {
      expect(
        BuildInfo.versionLabel(
          '3.1.0',
          '5',
          commit: 'a65ab3e4f1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6',
        ),
        '3.1.0+5 (a65ab3e)',
      );
    });

    test('Given no build commit (local build), When labelled, Then only '
        'the version and build number are shown', () {
      expect(BuildInfo.versionLabel('3.1.0', '5'), '3.1.0+5');
    });

    test('Given a commit shorter than 7 characters, When labelled, Then it '
        'is shown whole', () {
      expect(
        BuildInfo.versionLabel('3.1.0', '5', commit: 'abc'),
        '3.1.0+5 (abc)',
      );
    });
  });
}
