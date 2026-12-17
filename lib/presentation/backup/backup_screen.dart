// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004 / DEC-BCK-001 / DEC-BCK-003 / DEC-BCK-004 / RQ-DSN-001
// Backup and restore screen: create an encrypted backup, share or save it, restore one.
// Generated with Claude Code

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../data/providers/backup_providers.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/services/backup_service.dart';
import '../common/l10n_extension.dart';
import 'backup_file_saver.dart';

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
abstract final class _Layout {
  _Layout._();

  static const double screenPadding = SemanticTokens.spaceDefault;
  static const double cardPadding = SemanticTokens.spaceDefault;
  static const double spacing = SemanticTokens.spaceMedium;
  static const double progressSize = SemanticTokens.indicatorSmall;
  static const double progressStroke = SemanticTokens.strokeEmphasis;
}

/// Backup and restore screen -- RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003.
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(_Layout.screenPadding),
        children: const [
          _CreateBackupCard(),
          SizedBox(height: _Layout.spacing),
          _RestoreCard(),
        ],
      ),
    );
  }
}

/// Validates the password pair of the creation form -- RQ-BCK-001 / DEC-BCK-002.
String? validateBackupPassword(BuildContext context, String? value) {
  if ((value ?? '').length < BackupConstants.minPasswordLength) {
    return context.l10n.backupPasswordTooShort(
      BackupConstants.minPasswordLength,
    );
  }
  return null;
}

// ---------------------------------------------------------------------------
// Create
// ---------------------------------------------------------------------------

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
class _CreateBackupCard extends ConsumerStatefulWidget {
  const _CreateBackupCard();

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  ConsumerState<_CreateBackupCard> createState() => _CreateBackupCardState();
}

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
class _CreateBackupCardState extends ConsumerState<_CreateBackupCard> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _working = false;
  String? _backupPath;
  String? _error;
  String? _message;

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _working = true;
      _error = null;
      _message = null;
      _backupPath = null;
    });
    try {
      final path = await ref
          .read(backupServiceProvider)
          .createBackup(_password.text);
      if (!mounted) return;
      setState(() => _backupPath = path);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = context.l10n.backupFailed('$e'));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  Future<void> _share(String path) async {
    final subject = context.l10n.exportShareSubject;
    try {
      await ref.read(shareServiceProvider).shareFile(path, subject: subject);
    } on Object catch (e) {
      if (mounted) setState(() => _error = context.l10n.backupFailed('$e'));
      return;
    }
    await _markBackedUp();
  }

  /// RQ-BCK-004: the backup date changes only once the file has really left
  /// the app (Share completed or Save-as confirmed).
  Future<void> _markBackedUp() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.save(
      (await repo.load()).copyWith(lastBackupAt: DateTime.now().toUtc()),
    );
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  Future<void> _saveAs(String path) async {
    final title = context.l10n.exportSaveDialogTitle;
    try {
      final saved = await const BackupFileSaver().save(
        sourcePath: path,
        dialogTitle: title,
      );
      if (saved != null) {
        await _markBackedUp();
        if (mounted) {
          setState(() => _message = context.l10n.exportSaved(saved));
        }
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = context.l10n.backupFailed('$e'));
    }
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final path = _backupPath;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(_Layout.cardPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backupCreateTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: _Layout.spacing),
              Text(l10n.backupCreateBody),
              const SizedBox(height: _Layout.spacing),
              TextFormField(
                controller: _password,
                obscureText: true,
                enabled: !_working,
                decoration: InputDecoration(labelText: l10n.backupPassword),
                validator: (v) => validateBackupPassword(context, v),
              ),
              const SizedBox(height: _Layout.spacing),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                enabled: !_working,
                decoration: InputDecoration(
                  labelText: l10n.backupPasswordConfirm,
                ),
                validator: (v) =>
                    v != _password.text ? l10n.backupPasswordMismatch : null,
              ),
              const SizedBox(height: _Layout.spacing),
              Text(
                l10n.backupPasswordWarning,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: _Layout.spacing),
              if (_working)
                _Progress(label: l10n.backupCreating)
              else
                FilledButton(
                  onPressed: _create,
                  child: Text(l10n.backupCreate),
                ),
              if (path != null) ...[
                const SizedBox(height: _Layout.spacing),
                Text(l10n.backupCreated),
                const SizedBox(height: _Layout.spacing),
                Wrap(
                  spacing: _Layout.spacing,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.exportShare),
                      onPressed: () => _share(path),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.save_alt),
                      label: Text(l10n.exportSaveAs),
                      onPressed: () => _saveAs(path),
                    ),
                  ],
                ),
              ],
              if (_message != null) ...[
                const SizedBox(height: _Layout.spacing),
                Text(_message!),
              ],
              if (_error != null) ...[
                const SizedBox(height: _Layout.spacing),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Restore
// ---------------------------------------------------------------------------

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
class _RestoreCard extends ConsumerStatefulWidget {
  const _RestoreCard();

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  ConsumerState<_RestoreCard> createState() => _RestoreCardState();
}

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
class _RestoreCardState extends ConsumerState<_RestoreCard> {
  final _password = TextEditingController();
  String? _path;
  String? _fileName;
  bool _working = false;
  String? _error;
  String? _message;

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles();
    final file = result?.files.single;
    if (file?.path == null) return;
    setState(() {
      _path = file!.path;
      _fileName = file.name;
      _error = null;
      _message = null;
    });
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  Future<void> _restore() async {
    final path = _path;
    if (path == null || _password.text.isEmpty) return;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backupRestoreConfirmTitle),
        content: Text(l10n.backupRestoreConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.backupRestore),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _working = true;
      _error = null;
      _message = null;
    });
    String? error;
    try {
      await ref.read(backupServiceProvider).restore(path, _password.text);
      // Restored media have new keys: drop images cached under the old ones.
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
    } on BackupWrongPasswordException {
      error = l10n.backupWrongPassword;
    } on BackupInvalidFileException {
      error = l10n.backupInvalidFile;
    } on Object catch (e) {
      error = l10n.backupFailed('$e');
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _error = error;
      _message = error == null ? l10n.backupRestored : null;
      if (error == null) _password.clear();
    });
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(_Layout.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.backupRestoreTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: _Layout.spacing),
            Text(l10n.backupRestoreBody),
            const SizedBox(height: _Layout.spacing),
            OutlinedButton.icon(
              icon: const Icon(Icons.folder_open),
              label: Text(_fileName ?? l10n.backupChooseFile),
              onPressed: _working ? null : _pick,
            ),
            if (_path != null) ...[
              const SizedBox(height: _Layout.spacing),
              TextField(
                controller: _password,
                obscureText: true,
                enabled: !_working,
                decoration: InputDecoration(labelText: l10n.backupPassword),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: _Layout.spacing),
              if (_working)
                _Progress(label: l10n.backupRestoring)
              else
                FilledButton(
                  onPressed: _password.text.isEmpty ? null : _restore,
                  child: Text(l10n.backupRestore),
                ),
            ],
            if (_message != null) ...[
              const SizedBox(height: _Layout.spacing),
              Text(_message!),
            ],
            if (_error != null) ...[
              const SizedBox(height: _Layout.spacing),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
class _Progress extends StatelessWidget {
  const _Progress({required this.label});

  final String label;

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / RQ-BCK-004
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: _Layout.progressSize,
          height: _Layout.progressSize,
          child: CircularProgressIndicator(strokeWidth: _Layout.progressStroke),
        ),
        const SizedBox(width: _Layout.spacing),
        Text(label),
      ],
    );
  }
}
