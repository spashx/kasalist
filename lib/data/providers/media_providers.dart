// RQ-MED-005 / RQ-SEC-003 / RQ-OBJ-017 / D-85 / D-88
// Riverpod providers for the media store and the delete-items use case.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/media_store.dart';
import '../../domain/usecases/delete_items_use_case.dart';
import '../../domain/usecases/duplicate_item_use_case.dart';
import 'repository_providers.dart';

part 'media_providers.g.dart';

/// The encrypted media store -- D-85.
///
/// Created asynchronously in `main()` (the media key comes from the OS
/// keystore) and injected with `overrideWithValue`, like the database.
@Riverpod(keepAlive: true)
MediaStore mediaStore(Ref ref) {
  throw UnimplementedError(
    'mediaStoreProvider must be overridden in ProviderScope at app startup.',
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
