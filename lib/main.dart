// RQ-BCK-002 / RQ-NFR-001 / RQ-NFR-002 / RQ-LNG-001 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / RQ-OCR-008 / DEC-OCR-012 / DEC-NFR-007 / DEC-NFR-008 / DEC-NFR-009 / DEC-NFR-011 / DEC-DAT-004 / DEC-NFR-012 / DEC-NFR-013 / DEC-NFR-014 / DEC-NFR-015 / DEC-SEC-003
// Application entry point.
//
// Initialisation order (DEC-DAT-004):
//   1. WidgetsFlutterBinding -- required before any platform channel call.
//   2. KeystoreService -- retrieves or generates the 256-bit encryption key
//      from the OS keystore (RQ-SEC-001).
//   3. createEncryptedDatabase -- opens the SQLCipher-encrypted SQLite file
//      (RQ-DAT-001 / RQ-DAT-002).
//   4. ProviderScope override -- injects the ready database into Riverpod (DEC-NFR-007).
//   5. runApp -- first frame rendered only after DB is available.
// v2.0 (ADR-DAT-004 / ADR-LNG-001 / ADR-MED-002): media store creation, startup storage
// maintenance (legacy relocation, temp purge, garbage collection) and
// localization (RQ-LNG-001); app lock overlay (RQ-SEC-005 / DEC-SEC-003). Generated with Claude Code (v2.0 changes).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/router.dart';
import 'core/theme/app_theme.dart';
import 'data/backup/restore_recovery.dart';
import 'data/database/database_factory.dart';
import 'data/keystore/keystore_service.dart';
import 'data/media/encrypted_media_store.dart';
import 'data/media/media_cipher.dart';
import 'data/media/media_paths.dart';
import 'data/migration/startup_maintenance.dart';
import 'data/providers/database_providers.dart';
import 'data/providers/media_providers.dart';
import 'data/recognition/pdf_renderer_cache_cleaner.dart';
import 'l10n/generated/app_localizations.dart';
import 'presentation/app_lock/app_lock_overlay.dart';
import 'presentation/common/locale_provider.dart';

// RQ-BCK-002 / RQ-NFR-001 / RQ-NFR-002 / RQ-LNG-001 / RQ-SEC-002 / RQ-SEC-003
// RQ-SEC-004 / RQ-SEC-001 / RQ-DAT-001 / RQ-DAT-002 / RQ-SEC-005
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // RQ-SEC-001 / DEC-DAT-003: obtain the device-specific encryption key.
  final keystore = KeystoreService();
  final encryptionKey = await keystore.getOrCreateEncryptionKey();

  // RQ-DAT-001 / RQ-DAT-002 / DEC-DAT-002: open the SQLCipher-encrypted database.
  final database = await createEncryptedDatabase(encryptionKey);

  // RQ-SEC-003 / DEC-MED-007 / DEC-MED-008: encrypted media store.
  final mediaPaths = await MediaPaths.resolve();
  final mediaCipher = MediaCipher(await keystore.getOrCreateMediaKey());
  final mediaStore = EncryptedMediaStore(
    paths: mediaPaths,
    cipher: mediaCipher,
  );

  // RQ-SEC-002 / RQ-SEC-004 / DEC-DAT-012 / DEC-MED-010: storage maintenance before UI.
  // D11: a maintenance failure must never prevent the app from starting.
  try {
    await StartupMaintenance(
      database,
      mediaStore,
      recovery: RestoreRecovery(database: database, paths: mediaPaths),
    ).run();
  } on Object catch (error) {
    debugPrint('Startup maintenance failed: $error');
  }

  // RQ-OCR-008 / DEC-OCR-012: remove decrypted PDF copies left by an
  // interrupted recognition (Android only, inside the cleaner).
  try {
    await PdfRendererCacheCleaner().clean();
  } on Object catch (error) {
    debugPrint('PDF renderer cache cleanup failed: $error');
  }

  runApp(
    ProviderScope(
      overrides: [
        // DEC-NFR-007 / DEC-DAT-004: inject the pre-opened database before any widget renders.
        appDatabaseProvider.overrideWithValue(database),
        mediaStoreProvider.overrideWithValue(mediaStore),
        // RQ-BCK-002 / DEC-BCK-004: the backup service needs the same paths and key.
        mediaPathsProvider.overrideWithValue(mediaPaths),
        mediaCipherProvider.overrideWithValue(mediaCipher),
      ],
      child: const FlutinsApp(),
    ),
  );
}

/// Root application widget -- RQ-NFR-001 / RQ-NFR-002 / DEC-NFR-008 / DEC-NFR-012 / DEC-NFR-015.
class FlutinsApp extends ConsumerWidget {
  const FlutinsApp({super.key});

  // RQ-NFR-001 / RQ-NFR-002
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      // RQ-LNG-001 / DEC-LNG-004: French / English, user override or system locale.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // DEC-NFR-012: Professional blue-grey seed color for light mode (RQ-NFR-002).
      theme: buildLightTheme(),
      // DEC-NFR-015: Dark mode with adapted seed color; follows OS preference.
      darkTheme: buildDarkTheme(),
      // DEC-NFR-008: go_router provides the routing delegate and information parser.
      routerConfig: appRouter,
      // RQ-SEC-005 / DEC-SEC-003: lock overlay above the navigator.
      builder: (context, child) => AppLockOverlay(child: child),
    );
  }
}
