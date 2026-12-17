// RQ-SEC-005 / DEC-SEC-003
// Stacks the lock screen above the navigator while the app is not unlocked.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock_controller.dart';
import 'lock_screen.dart';

/// Wraps [child] (the navigator) with the opaque lock overlay -- DEC-SEC-003.
///
/// The child stays mounted so the navigation stack is preserved, but it is
/// not rendered, focusable or reachable while locked.
/// RQ-SEC-005
class AppLockOverlay extends ConsumerWidget {
  const AppLockOverlay({super.key, required this.child});

  final Widget? child;

  // RQ-SEC-005
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appLockControllerProvider);
    final locked = state != AppLockState.unlocked;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Offstage(
          offstage: locked,
          child: TickerMode(
            enabled: !locked,
            child: ExcludeFocus(
              excluding: locked,
              child: child ?? const SizedBox(),
            ),
          ),
        ),
        if (state == AppLockState.pending)
          const _PendingScreen()
        else if (locked)
          const LockScreen(),
      ],
    );
  }
}

/// Opaque neutral screen shown while the settings load -- never prompts (D13).
/// RQ-SEC-005
class _PendingScreen extends StatelessWidget {
  const _PendingScreen();

  // RQ-SEC-005
  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key('lockPendingScreen'),
    backgroundColor: Theme.of(context).colorScheme.surface,
  );
}
