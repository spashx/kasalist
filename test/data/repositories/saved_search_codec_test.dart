// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-016 / RQ-SET-003
// Unit tests of the JSON codec of the saved searches settings value.
// Generated with Claude Code

import 'package:flutins/data/repositories/saved_search_codec.dart';
import 'package:flutins/domain/dossier/dossier_status_filter.dart';
import 'package:flutins/domain/value_objects/saved_search.dart';
import 'package:flutter_test/flutter_test.dart';

const String _malformed = '{not json';
const String _notAList = '{"name":"x"}';
const String _mixed =
    '[{"name":"Kept","dossierStatuses":["warranty","bogus"]},'
    '{"query":"no name"},42,{"name":"  "}]';

// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-016
void main() {
  group('SavedSearchCodec -- RQ-SCR-014 / DEC-SCR-014', () {
    test('Given saved searches, When encoded then decoded, Then the same '
        'list is returned in order', () {
      const list = [
        SavedSearch(
          name: 'Office electronics',
          query: 'sony',
          categories: {'Electronics'},
          rooms: {'Office'},
          tagIds: {'t1', 't2'},
          dossierStatuses: {
            DossierStatusFilter.notJustified,
            DossierStatusFilter.incomplete,
          },
        ),
        SavedSearch(name: 'Kitchen'),
      ];
      expect(SavedSearchCodec.decode(SavedSearchCodec.encode(list)), list);
    });

    test('Given null, malformed or non-list JSON, When decoded, Then an '
        'empty list is returned', () {
      expect(SavedSearchCodec.decode(null), isEmpty);
      expect(SavedSearchCodec.decode(_malformed), isEmpty);
      expect(SavedSearchCodec.decode(_notAList), isEmpty);
    });

    test('Given entries without valid name and an unknown dossier status, '
        'When decoded, Then they are skipped (DEC-SCR-016)', () {
      expect(SavedSearchCodec.decode(_mixed), const [
        SavedSearch(
          name: 'Kept',
          dossierStatuses: {DossierStatusFilter.warranty},
        ),
      ]);
    });
  });
}
