// RQ-SCR-004 / RQ-TAG-006 / DEC-SCR-003 / DEC-SCR-012
// Riverpod stream provider exposing the current list of tags. Used by the
// home screen to resolve tag ids to names for search filtering.
// Model: Claude Opus 4.6

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/entities/tag.dart';

part 'tag_list_provider.g.dart';

/// Reactive tag list -- streams the full set of [Tag] entities from the
/// repository. Rebuilds automatically when tags are added, renamed, or
/// deleted -- DEC-SCR-003 / RQ-SCR-004.
@riverpod
Stream<List<Tag>> tagList(TagListRef ref) {
  return ref.watch(tagRepositoryProvider).watchTags();
}

/// Reactive tag usage counts (tagId -> item count); absent tag = 0 --
/// RQ-TAG-006 / DEC-SCR-012.
@riverpod
Stream<Map<String, int>> tagUsage(TagUsageRef ref) {
  return ref.watch(tagRepositoryProvider).watchTagUsage();
}
