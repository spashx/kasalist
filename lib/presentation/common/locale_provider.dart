// RQ-LNG-001 / RQ-SET-002 / DEC-LNG-004
// Derives the application locale from the language setting.
// Generated with Claude Code

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';

part 'locale_provider.g.dart';

/// Locale forced by the user, or `null` to follow the OS -- RQ-LNG-001.
///
/// When the OS language is unsupported, MaterialApp falls back to the first
/// supported locale (English), as required by RQ-LNG-001.
@Riverpod(keepAlive: true)
Locale? locale(Ref ref) {
  final code = ref.watch(appSettingsProvider).valueOrNull?.languageCode;
  return code == null ? null : Locale(code);
}
