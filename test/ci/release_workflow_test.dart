// RQ-WEB-003 / RQ-SGN-002 / RQ-SGN-003
// ADR-WEB-002 / DEC-WEB-006 / DEC-WEB-007 / DEC-WEB-008 / DEC-WEB-009
// Invariants of the workflows that publish a GitHub release.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _buildWorkflow = '.github/workflows/flutter-build.yaml';
const String _releaseWorkflow = '.github/workflows/release.yaml';
const String _scriptsFolder = '.github/scripts';
const String _publishJob = 'publish';
const String _prepareJob = 'prepare';
const String _rehearseJob = 'rehearse';
const String _writePermission = 'contents: write';
const String _publishCondition =
    "if: github.event_name == 'workflow_dispatch' && "
    "github.ref == 'refs/heads/main'";
const List<String> _signingSecrets = [
  'ANDROID_KEYSTORE_BASE64',
  'ANDROID_KEYSTORE_PASSWORD',
  'ANDROID_KEY_ALIAS',
  'ANDROID_KEY_PASSWORD',
];

/// Reference to the secrets context inside a workflow expression.
/// RQ-SGN-003 / DEC-WEB-008
final RegExp _secretsContext = RegExp(r'\$\{\{[^}]*\bsecrets\b');

/// Password given to keytool or apksigner as an argument, instead of the name
/// of the environment variable holding it.
/// RQ-SGN-003 / DEC-WEB-008
final RegExp _passwordArgument = RegExp(
  r'-(?:storepass|keypass|ks-pass|key-pass)\s+(?!env:)',
);

/// Workflow [path] without its comment lines.
/// RQ-WEB-003
String _workflow(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('#'))
    .join('\n');

/// Top-level block [key] of [workflow], such as "on" or "jobs".
/// RQ-WEB-003
String _block(String workflow, String key) {
  final match = RegExp(
    '^$key:\\n((?:(?: .*)?\\n)*)',
    multiLine: true,
  ).firstMatch('$workflow\n');
  expect(match, isNotNull, reason: 'block "$key" not found');
  return match!.group(1)!;
}

/// Jobs of [workflow]: name and body.
/// RQ-WEB-003
Map<String, String> _jobs(String workflow) {
  final parts = _block(
    workflow,
    'jobs',
  ).split(RegExp(r'^(?=  [\w-]+:\s*$)', multiLine: true));
  return {
    for (final part in parts)
      if (part.trim().isNotEmpty) part.trimLeft().split(':').first: part,
  };
}

/// Script bodies found in the `run:` steps of [workflow].
/// RQ-SGN-003
Iterable<String> _runBodies(String workflow) => RegExp(
  r'^( +)(?:- )?run: (?:\|\n((?:\1 +.*\n|\n)*)|(.*)\n)',
  multiLine: true,
).allMatches('$workflow\n').map((m) => m.group(2) ?? m.group(3)!);

// RQ-WEB-003 / RQ-SGN-002 / RQ-SGN-003
void main() {
  group('Build workflow -- RQ-WEB-003 / RQ-SGN-002 / DEC-WEB-006', () {
    test('Given the build workflow, When its triggers and jobs are read, Then '
        'no tag starts it and it cannot publish a release', () {
      final build = _workflow(_buildWorkflow);
      expect(_block(build, 'on'), isNot(contains('tags')));
      expect(_jobs(build).keys, isNot(contains('release')));
      expect(build, isNot(contains(_writePermission)));
    });
  });

  group('Release workflow -- RQ-WEB-003 / DEC-WEB-006', () {
    test('Given the release workflow, When its triggers are read, Then it is '
        'started by hand or rehearsed on a pull request, nothing else', () {
      final triggers = RegExp(r'^  ([\w]+):', multiLine: true)
          .allMatches(_block(_workflow(_releaseWorkflow), 'on'))
          .map((m) => m.group(1));
      expect(triggers, ['workflow_dispatch', 'pull_request']);
    });

    test('Given the release workflow, When its jobs are read, Then only the '
        'publish job, run by hand on main, can write to the repository', () {
      final workflow = _workflow(_releaseWorkflow);
      final jobs = _jobs(workflow);
      expect(jobs.keys, [_prepareJob, _rehearseJob, _publishJob]);
      expect(_block(workflow, 'permissions').trim(), 'contents: read');
      expect(jobs[_publishJob], contains(_publishCondition));
      for (final job in jobs.entries) {
        expect(
          job.value.contains(': write'),
          job.key == _publishJob,
          reason: job.key,
        );
        expect(
          job.value.contains('publish-release.sh'),
          job.key == _publishJob,
          reason: job.key,
        );
      }
    });

    test(
      'Given the release workflow, When its jobs are read, Then the binaries '
      'come from the main build and nothing is rebuilt',
      () {
        final workflow = _workflow(_releaseWorkflow);
        expect(_jobs(workflow)[_prepareJob], contains('gh run download'));
        expect(workflow, isNot(contains('flutter build')));
      },
    );
  });

  group(
    'Signing key -- RQ-SGN-002 / RQ-SGN-003 / DEC-WEB-007 / DEC-WEB-008',
    () {
      test(
        'Given the release workflow, When the use of the secrets is read, Then '
        'only the publish job receives them',
        () {
          final workflow = _workflow(_releaseWorkflow);
          final jobs = _jobs(workflow);
          for (final secret in _signingSecrets) {
            expect(jobs[_publishJob], contains('secrets.$secret'));
          }
          expect(jobs[_publishJob], contains('vars.ANDROID_CERT_SHA256'));
          expect(jobs[_prepareJob], isNot(contains(_secretsContext)));
          expect(jobs[_rehearseJob], isNot(contains(_secretsContext)));
          expect(
            workflow.split('jobs:').first,
            isNot(contains(_secretsContext)),
          );
        },
      );

      test('Given the publish job, When its steps are read, Then the APK is '
          'signed before the publication and the key file always removed', () {
        final publish = _jobs(_workflow(_releaseWorkflow))[_publishJob]!;
        expect(
          publish.indexOf('sign-apk.sh'),
          allOf(isNonNegative, lessThan(publish.indexOf('publish-release.sh'))),
        );
        expect(publish, contains('if: always()'));
      });

      test('Given the release workflow, When its shell steps are read, Then no '
          'expression is expanded in a script', () {
        final bodies = _runBodies(_workflow(_releaseWorkflow)).toList();
        expect(bodies, isNotEmpty);
        for (final body in bodies) {
          expect(body, isNot(contains(r'${{')));
        }
      });

      test(
        'Given the release scripts, When the passwords are read, Then none is '
        'written on a command line',
        () {
          final scripts = Directory(
            _scriptsFolder,
          ).listSync().whereType<File>().where((f) => f.path.endsWith('.sh'));
          expect(scripts, isNotEmpty);
          for (final script in scripts) {
            expect(
              script.readAsStringSync(),
              isNot(contains(_passwordArgument)),
              reason: script.path,
            );
          }
        },
      );
    },
  );

  group('Key files -- RQ-SGN-003', () {
    test('Given the ignored files, When they are read, Then a signing key '
        'cannot be added by mistake', () {
      final ignored = File('.gitignore').readAsLinesSync();
      expect(
        ignored,
        containsAll(['*.jks', '*.keystore', '*.p12', 'key.properties']),
      );
    });
  });
}
