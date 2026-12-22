// RQ-BCK-001 / RQ-MED-005 / RQ-SEC-003 / RQ-OBJ-017 / DEC-MED-007 / DEC-MED-010
// Riverpod providers for the media store and the delete-items use case.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/media_store.dart';
import '../media/media_cipher.dart';
import '../media/media_paths.dart';
import '../../domain/usecases/delete_items_use_case.dart';
import '../../domain/usecases/duplicate_item_use_case.dart';
import 'repository_providers.dart';

part 'media_providers.g.dart';

/// The encrypted media store -- DEC-MED-007.
///
/// Created asynchronously in `main()` (the media key comes from the OS
/// keystore) and injected with `overrideWithValue`, like the database.
/// RQ-BCK-001 / RQ-MED-005 / RQ-SEC-003 / RQ-OBJ-017
@Riverpod(keepAlive: true)
MediaStore mediaStore(Ref ref) {
  throw UnimplementedError(
    'mediaStoreProvider must be overridden in ProviderScope at app startup.',
  );
}

/// File-system layout of the media store, shared with the backup service
/// (RQ-BCK-002 / DEC-BCK-004). Overridden at startup.
@Riverpod(keepAlive: true)
MediaPaths mediaPaths(Ref ref) {
  throw UnimplementedError(
    'mediaPathsProvider must be overridden in ProviderScope at app startup.',
  );
}

/// Device media cipher, shared with the backup service (RQ-BCK-002 / DEC-MED-008).
/// Overridden at startup.
@Riverpod(keepAlive: true)
MediaCipher mediaCipher(Ref ref) {
  throw UnimplementedError(
    'mediaCipherProvider must be overridden in ProviderScope at app startup.',
  );
}

/// Deletes items and their media files -- RQ-OBJ-010 / RQ-MED-005.
@Riverpod(keepAlive: true)
DeleteItemsUseCase deleteItemsUseCase(Ref ref) => DeleteItemsUseCase(
  ref.watch(itemRepositoryProvider),
  ref.watch(mediaStoreProvider),
);

/// Duplicates an item and its media files -- RQ-OBJ-017.
@Riverpod(keepAlive: true)
DuplicateItemUseCase duplicateItemUseCase(Ref ref) => DuplicateItemUseCase(
  ref.watch(itemRepositoryProvider),
  ref.watch(mediaStoreProvider),
);
