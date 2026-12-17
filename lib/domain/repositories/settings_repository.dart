// RQ-SET-003 / DEC-DAT-013
// Repository interface for user settings persistence.
// Lives in Domain; implementation lives in Data (Clean Architecture DEC-NFR-009).
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

import '../entities/app_settings.dart';

/// Contract for reading and writing [AppSettings] -- RQ-SET-003.
abstract interface class SettingsRepository {
  /// Emits the current settings, then every change.
  /// RQ-SET-003
  Stream<AppSettings> watch();

  /// Returns the current settings ([AppSettings.defaults] for unset values).
  /// RQ-SET-003
  Future<AppSettings> load();

  /// Persists every field of [settings].
  /// RQ-SET-003
  Future<void> save(AppSettings settings);
}
