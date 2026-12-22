// RQ-DET-001 / DEC-SCR-004
// Riverpod stream provider exposing one item, live, for the detail screens.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/entities/item.dart';

part 'item_detail_provider.g.dart';

/// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
@riverpod
Stream<Item?> itemDetail(Ref ref, String id) =>
    ref.watch(itemRepositoryProvider).watchItem(id);
