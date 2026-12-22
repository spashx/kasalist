// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003 / DEC-NFR-007 / DEC-DAT-005 / DEC-DAT-013
// RQ-SEL-006 / DEC-SEL-005
// Riverpod providers for the three domain repository implementations.
// Each provider is keepAlive -- repositories are app-lifetime singletons.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/repositories/item_repository.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/media_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/tag_repository.dart';
import '../../domain/usecases/assign_items_attribute_use_case.dart';
import '../providers/database_providers.dart';
import '../repositories/item_repository_impl.dart';
import '../repositories/media_repository_impl.dart';
import '../repositories/settings_repository_impl.dart';
import '../repositories/tag_repository_impl.dart';

part 'repository_providers.g.dart';

/// Provides the singleton [ItemRepository] backed by [ItemRepositoryImpl].
///
/// Depends on [appDatabaseProvider] which must be overridden in ProviderScope
/// at app startup (DEC-DAT-004).
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
@Riverpod(keepAlive: true)
ItemRepository itemRepository(ItemRepositoryRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return ItemRepositoryImpl(db);
}

/// Provides the singleton [TagRepository] backed by [TagRepositoryImpl].
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
@Riverpod(keepAlive: true)
TagRepository tagRepository(TagRepositoryRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return TagRepositoryImpl(db);
}

/// Provides the singleton [MediaRepository] backed by [MediaRepositoryImpl].
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
@Riverpod(keepAlive: true)
MediaRepository mediaRepository(MediaRepositoryRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return MediaRepositoryImpl(db);
}

/// Settings persistence -- RQ-SET-003 / DEC-DAT-013.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsRepositoryImpl(db);
}

/// Current settings, updated on every change -- RQ-SET-003 / DEC-DAT-013.
@Riverpod(keepAlive: true)
Stream<AppSettings> appSettings(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watch();

/// Batch room / category / tag assignment -- RQ-SEL-006 / DEC-SEL-005.
@Riverpod(keepAlive: true)
AssignItemsAttributeUseCase assignItemsAttributeUseCase(Ref ref) =>
    AssignItemsAttributeUseCase(ref.watch(itemRepositoryProvider));
