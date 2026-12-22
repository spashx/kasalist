// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005 / DEC-DAT-013 / DEC-LNG-004 / DEC-SEC-004 / DEC-SCR-004 / RQ-DSN-001 / RQ-SEC-006 / RQ-OCR-010 / RQ-OCR-012
// Settings screen: language, currency, owner information, security, backup.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/constants/app_constants.dart';
import '../../core/formatting/app_formatters.dart';
import '../../core/router/app_routes.dart';
import '../../data/providers/device_auth_providers.dart';
import '../../data/providers/recognition_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../common/l10n_extension.dart';
import '../item_form/recognition/recognition_labels.dart';
import 'settings_controller.dart';

/// Owner-information fields, in display order.
/// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
enum _OwnerField { name, address, insurer, policy }

/// Settings screen -- RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const int _addressMaxLines = 4;

  final Map<_OwnerField, TextEditingController> _controllers = {
    for (final f in _OwnerField.values) f: TextEditingController(),
  };
  final Map<_OwnerField, FocusNode> _focusNodes = {
    for (final f in _OwnerField.values) f: FocusNode(),
  };
  bool _initialised = false;

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  @override
  void initState() {
    super.initState();
    for (final field in _OwnerField.values) {
      _focusNodes[field]!.addListener(() {
        if (!_focusNodes[field]!.hasFocus) _persist(field);
      });
    }
  }

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final n in _focusNodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  /// Fills the controllers once, from the first loaded settings.
  /// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  void _initFrom(AppSettings s) {
    if (_initialised) return;
    _initialised = true;
    _controllers[_OwnerField.name]!.text = s.ownerName ?? '';
    _controllers[_OwnerField.address]!.text = s.ownerAddress ?? '';
    _controllers[_OwnerField.insurer]!.text = s.insurerName ?? '';
    _controllers[_OwnerField.policy]!.text = s.policyNumber ?? '';
  }

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  void _persist(_OwnerField field) {
    final text = _controllers[field]!.text;
    final controller = ref.read(settingsControllerProvider.notifier);
    switch (field) {
      case _OwnerField.name:
        controller.setOwnerName(text);
      case _OwnerField.address:
        controller.setOwnerAddress(text);
      case _OwnerField.insurer:
        controller.setInsurerName(text);
      case _OwnerField.policy:
        controller.setPolicyNumber(text);
    }
  }

  /// RQ-SEC-006: enabling needs a successful authentication first (DEC-SEC-004); disabling
  /// does not -- RQ-SEC-005.
  Future<void> _toggleAppLock(bool enable) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    if (enable) {
      final ok = await ref
          .read(deviceAuthenticatorProvider)
          .authenticate(context.l10n.lockReason);
      if (!ok) return;
    }
    await controller.setAppLockEnabled(enable);
  }

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settingsAsync = ref.watch(appSettingsProvider);
    final recognitionLanguages = ref.watch(recognitionLanguagesProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(l10n.commonError('$err'))),
        data: (settings) {
          _initFrom(settings);
          final formatters = AppFormatters(
            l10n.localeName,
            settings.currencyCode,
          );
          final lastBackup = settings.lastBackupAt;
          // RQ-SEC-005 / DEC-SEC-004: the switch needs device authentication.
          final authSupported =
              ref.watch(deviceAuthSupportedProvider).valueOrNull ?? false;
          return ListView(
            children: <Widget>[
              _SectionHeader(l10n.settingsSectionGeneral),
              ListTile(
                title: Text(l10n.settingsLanguage),
                trailing: DropdownButton<String?>(
                  key: const Key('settingsLanguageDropdown'),
                  value: settings.languageCode,
                  onChanged: controller.setLanguage,
                  items: <DropdownMenuItem<String?>>[
                    DropdownMenuItem<String?>(
                      child: Text(l10n.settingsLanguageSystem),
                    ),
                    DropdownMenuItem<String?>(
                      value: SupportedLanguages.english,
                      child: Text(l10n.settingsLanguageEnglish),
                    ),
                    DropdownMenuItem<String?>(
                      value: SupportedLanguages.french,
                      child: Text(l10n.settingsLanguageFrench),
                    ),
                  ],
                ),
              ),
              // RQ-OCR-010 / RQ-OCR-012 / DEC-OCR-009: registered languages only.
              ListTile(
                title: Text(l10n.settingsRecognitionLanguage),
                trailing: DropdownButton<String?>(
                  key: const Key('settingsRecognitionLanguageDropdown'),
                  value: recognitionLanguages
                      .byCode(settings.recognitionLanguageCode)
                      ?.languageCode,
                  onChanged: controller.setRecognitionLanguage,
                  items: <DropdownMenuItem<String?>>[
                    DropdownMenuItem<String?>(
                      child: Text(l10n.recognitionLanguageApplication),
                    ),
                    for (final code in recognitionLanguages.codes)
                      DropdownMenuItem<String?>(
                        value: code,
                        child: Text(recognitionLanguageName(l10n, code)),
                      ),
                  ],
                ),
              ),
              ListTile(
                title: Text(l10n.settingsCurrency),
                trailing: DropdownButton<String>(
                  key: const Key('settingsCurrencyDropdown'),
                  value: settings.currencyCode,
                  onChanged: (code) {
                    if (code != null) controller.setCurrency(code);
                  },
                  items: <DropdownMenuItem<String>>[
                    for (final code in SupportedCurrencies.codes)
                      DropdownMenuItem<String>(
                        value: code,
                        child: Text(
                          '$code (${_symbol(l10n.localeName, code)})',
                        ),
                      ),
                  ],
                ),
              ),
              _SectionHeader(l10n.settingsSectionOwner),
              _OwnerTextField(
                fieldKey: const Key('settingsOwnerName'),
                label: l10n.settingsOwnerName,
                controller: _controllers[_OwnerField.name]!,
                focusNode: _focusNodes[_OwnerField.name]!,
                onSubmitted: () => _persist(_OwnerField.name),
              ),
              _OwnerTextField(
                fieldKey: const Key('settingsOwnerAddress'),
                label: l10n.settingsOwnerAddress,
                controller: _controllers[_OwnerField.address]!,
                focusNode: _focusNodes[_OwnerField.address]!,
                maxLines: _addressMaxLines,
                onSubmitted: () => _persist(_OwnerField.address),
              ),
              _OwnerTextField(
                fieldKey: const Key('settingsInsurerName'),
                label: l10n.settingsInsurerName,
                controller: _controllers[_OwnerField.insurer]!,
                focusNode: _focusNodes[_OwnerField.insurer]!,
                onSubmitted: () => _persist(_OwnerField.insurer),
              ),
              _OwnerTextField(
                fieldKey: const Key('settingsPolicyNumber'),
                label: l10n.settingsPolicyNumber,
                controller: _controllers[_OwnerField.policy]!,
                focusNode: _focusNodes[_OwnerField.policy]!,
                onSubmitted: () => _persist(_OwnerField.policy),
              ),
              _SectionHeader(l10n.settingsSectionSecurity),
              SwitchListTile(
                key: const Key('settingsAppLockSwitch'),
                title: Text(l10n.settingsAppLock),
                subtitle: Text(
                  authSupported
                      ? l10n.settingsAppLockDescription
                      : l10n.settingsAppLockUnsupported,
                ),
                value: settings.appLockEnabled,
                onChanged: authSupported ? _toggleAppLock : null,
              ),
              _SectionHeader(l10n.settingsSectionBackup),
              ListTile(
                key: const Key('settingsBackupTile'),
                leading: const Icon(Icons.backup_outlined),
                title: Text(l10n.settingsBackup),
                subtitle: Text(
                  lastBackup == null
                      ? l10n.settingsNeverBackedUp
                      : l10n.settingsLastBackup(
                          formatters.dateTime(lastBackup),
                        ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.backup),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Currency symbol of [code] in [localeName], e.g. "$" for USD.
  /// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  static String _symbol(String localeName, String code) =>
      NumberFormat.simpleCurrency(
        locale: localeName,
        name: code,
      ).currencySymbol;
}

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.formSectionSpacing,
        AppConstants.formSectionSpacing,
        AppConstants.formSectionSpacing,
        SemanticTokens.spaceCompact,
      ),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
class _OwnerTextField extends StatelessWidget {
  const _OwnerTextField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    this.maxLines = 1,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;
  final int maxLines;

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004 / RQ-SEC-005
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.formSectionSpacing,
        vertical: SemanticTokens.spaceCompact,
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        minLines: 1,
        maxLines: maxLines,
        keyboardType: maxLines > 1 ? TextInputType.multiline : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => onSubmitted(),
      ),
    );
  }
}
