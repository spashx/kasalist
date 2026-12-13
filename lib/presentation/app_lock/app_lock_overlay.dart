// RQ-SEC-005 / D-98
// Stacks the lock screen above the navigator while the app is not unlocked.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock_controller.dart';
import 'lock_screen.dart';

/// Wraps [child] (the navigator) with the opaque lock overlay -- D-98.
///
/// The child stays mounted so the navigation stack is preserved, but it is
/// not rendered, focusable or reachable while locked.
class AppLockOverlay extends ConsumerWidget {
  const AppLockOverlay({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked =
        ref.watch(appLockControllerProvider) != AppLockState.unlocked;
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
        if (locked) const LockScreen(),
      ],
    );
  }
}
