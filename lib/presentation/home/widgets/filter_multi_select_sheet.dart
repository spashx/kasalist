// RQ-SCR-007 / DEC-SCR-006 / RQ-DSN-001
// Bottom sheet with checkable options, used by the filter chips.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../common/l10n_extension.dart';

/// One selectable option: stable [id] and display [label].
/// RQ-SCR-007
class FilterOption {
  const FilterOption(this.id, this.label);

  final String id;
  final String label;
}

/// Shows a multi-select sheet; [onChanged] is called on every toggle with the
/// new selection -- RQ-SCR-007.
Future<void> showFilterMultiSelectSheet({
  required BuildContext context,
  required String title,
  required List<FilterOption> options,
  required Set<String> selected,
  required ValueChanged<Set<String>> onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _Sheet(
      title: title,
      options: options,
      initial: selected,
      onChanged: onChanged,
    ),
  );
}

// RQ-SCR-007
class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.title,
    required this.options,
    required this.initial,
    required this.onChanged,
  });

  final String title;
  final List<FilterOption> options;
  final Set<String> initial;
  final ValueChanged<Set<String>> onChanged;

  // RQ-SCR-007
  @override
  State<_Sheet> createState() => _SheetState();
}

// RQ-SCR-007
class _SheetState extends State<_Sheet> {
  static const double _maxHeightFactor = 0.6;
  static const double _padding = SemanticTokens.spaceDefault;

  late final Set<String> _selected = {...widget.initial};

  // RQ-SCR-007
  void _toggle(String id, bool on) {
    setState(() => on ? _selected.add(id) : _selected.remove(id));
    widget.onChanged({..._selected});
  }

  // RQ-SCR-007
  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * _maxHeightFactor;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(_padding),
              child: Text(
                widget.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (widget.options.isEmpty)
              Padding(
                padding: const EdgeInsets.all(_padding),
                child: Text(context.l10n.commonNone),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in widget.options)
                      CheckboxListTile(
                        value: _selected.contains(option.id),
                        title: Text(option.label),
                        onChanged: (on) => _toggle(option.id, on ?? false),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(SemanticTokens.spaceSmall),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.commonDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
