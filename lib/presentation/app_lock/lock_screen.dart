// RQ-SEC-005 / DEC-SEC-002 / DEC-SEC-003 / RQ-DSN-001 / RQ-SEC-007
// Opaque full-screen lock overlay shown while the app is locked.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/constants/app_constants.dart';
import '../common/l10n_extension.dart';
import 'app_lock_controller.dart';

/// Lock screen -- RQ-SEC-005 / DEC-SEC-003. Prompts once automatically when shown.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  // RQ-SEC-005
  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

// RQ-SEC-005
class _LockScreenState extends ConsumerState<LockScreen> {
  static const double _iconSize = SemanticTokens.iconHero;

  bool _failed = false;

  // RQ-SEC-005
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  // RQ-SEC-005
  Future<void> _unlock() async {
    if (!mounted) return;
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .authenticate(context.l10n.lockReason);
    if (mounted) setState(() => _failed = !ok);
  }

  // RQ-SEC-005
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final busy =
        ref.watch(appLockControllerProvider) == AppLockState.authenticating;
    return Scaffold(
      key: const Key('lockScreen'),
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.formSectionSpacing),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.lock_outline,
                size: _iconSize,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppConstants.formSectionSpacing),
              Text(AppConstants.appName, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppConstants.formFieldSpacing),
              Text(l10n.lockTitle, style: theme.textTheme.titleMedium),
              if (_failed) ...<Widget>[
                const SizedBox(height: AppConstants.formFieldSpacing),
                Text(
                  l10n.lockFailed,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.formSectionSpacing),
              FilledButton(
                onPressed: busy ? null : _unlock,
                child: Text(l10n.lockUnlock),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
