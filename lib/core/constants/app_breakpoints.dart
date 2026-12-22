// RQ-NFR-003 / RQ-DET-004 / DEC-SCR-005 / DEC-DET-001 / RQ-DSN-001
// Width breakpoints driving the adaptive layouts.
// Generated with Claude Code

import '../theme/design_tokens.dart';

/// Layout breakpoints in logical pixels -- RQ-NFR-003.
abstract final class AppBreakpoints {
  AppBreakpoints._();

  /// From this width the home screen shows list and detail side by side
  /// (master-detail, DEC-SCR-005).
  static const double masterDetail =
      SemanticTokens.layoutBreakpointMasterDetail;

  /// Below this width the detail app bar keeps only the Edit action and
  /// moves the other actions into an overflow menu (RQ-DET-004 / DEC-DET-001).
  static const double compactActions = SemanticTokens.layoutBreakpointCompact;
}
