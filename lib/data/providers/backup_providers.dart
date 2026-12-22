// RQ-BCK-001 / RQ-BCK-002 / DEC-BCK-003
// Riverpod provider of the backup service.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/backup_service.dart';
import '../backup/backup_service_impl.dart';
import 'database_providers.dart';
import 'media_providers.dart';
import 'package_info_provider.dart';

part 'backup_providers.g.dart';

/// Encrypted backup and restore -- RQ-BCK-001 / RQ-BCK-002.
@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) => BackupServiceImpl(
  database: ref.watch(appDatabaseProvider),
  paths: ref.watch(mediaPathsProvider),
  deviceCipher: ref.watch(mediaCipherProvider),
  appVersion: ref.watch(packageInfoProvider).valueOrNull?.version ?? '',
);
