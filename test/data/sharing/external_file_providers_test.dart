// RQ-MED-013 / RQ-MED-014 / DEC-MED-013 / DEC-MED-017
// Unit tests of the platform binding of the external file providers.
// Generated with Claude Code

import 'package:flutins/data/providers/external_file_providers.dart';
import 'package:flutins/data/sharing/no_shared_file_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// RQ-MED-013 / RQ-MED-014 / DEC-MED-013 / DEC-MED-017
void main() {
  test('Given a platform other than Android and Windows (test host), When the '
      'providers are read, Then the empty source is bound and drop is off', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(sharedFileSourceProvider), isA<NoSharedFileSource>());
    expect(container.read(fileDropSupportedProvider), isFalse);
  });

  test('Given the empty source, When read, Then it has no initial file, no '
      'incoming file and release completes', () async {
    const source = NoSharedFileSource();

    expect(await source.initialFiles(), isEmpty);
    expect(await source.incomingFiles.isEmpty, isTrue);
    await expectLater(source.release(['/a']), completes);
  });
}
