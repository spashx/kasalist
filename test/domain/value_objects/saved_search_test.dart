// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015
// Unit tests of the SavedSearch value object.
// Generated with Claude Code

import 'package:flutins/domain/dossier/dossier_status_filter.dart';
import 'package:flutins/domain/value_objects/saved_search.dart';
import 'package:flutter_test/flutter_test.dart';

const String _name = 'Office electronics';

// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015
void main() {
  const search = SavedSearch(
    name: _name,
    query: 'sony',
    categories: {'Electronics'},
    rooms: {'Office'},
    tagIds: {'t1'},
    dossierStatuses: {DossierStatusFilter.warranty},
  );

  group('SavedSearch -- RQ-SCR-014 / DEC-SCR-014', () {
    test('Given two saved searches with the same content, When compared, '
        'Then they are equal with the same hash code', () {
      const copy = SavedSearch(
        name: _name,
        query: 'sony',
        categories: {'Electronics'},
        rooms: {'Office'},
        tagIds: {'t1'},
        dossierStatuses: {DossierStatusFilter.warranty},
      );
      expect(copy, search);
      expect(copy.hashCode, search.hashCode);
    });

    test('Given saved searches differing by one criterion, When compared, '
        'Then they are different', () {
      const other = SavedSearch(name: _name, query: 'sony');
      expect(other == search, isFalse);
    });

    test('Given a padded name in another case, When nameKey is computed, '
        'Then it equals the key of the trimmed name (DEC-SCR-015)', () {
      expect(SavedSearch.nameKey('  OFFICE Electronics '), search.key);
    });
  });
}
