// RQ-OBJ-001 / RQ-OBJ-020 / DEC-SCR-010
// Read-only date field opening a date picker, with an optional clear button.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../common/l10n_extension.dart';

/// First selectable year of the date picker.
const int _firstYear = 1900;

/// Last selectable year of the date picker.
const int _lastYear = 2100;

/// Date input; [value] null means "no date" (optional fields) -- RQ-OBJ-020.
class DateFormField extends StatefulWidget {
  const DateFormField({
    super.key,
    required this.label,
    required this.value,
    required this.formatters,
    required this.onChanged,
    this.onCleared,
  });

  final String label;
  final DateTime? value;
  final AppFormatters formatters;
  final ValueChanged<DateTime> onChanged;

  /// When non-null a clear button is shown while a date is set.
  final VoidCallback? onCleared;

  // RQ-OBJ-020
  @override
  State<DateFormField> createState() => _DateFormFieldState();
}

// RQ-OBJ-001 / RQ-OBJ-020
class _DateFormFieldState extends State<DateFormField> {
  late final TextEditingController _controller = TextEditingController(
    text: _display(),
  );

  // RQ-OBJ-001 / RQ-OBJ-020
  String _display() =>
      widget.value == null ? '' : widget.formatters.date(widget.value!);

  // RQ-OBJ-001 / RQ-OBJ-020
  @override
  void didUpdateWidget(DateFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = _display();
    if (_controller.text != text) _controller.text = text;
  }

  // RQ-OBJ-001 / RQ-OBJ-020
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-OBJ-001 / RQ-OBJ-020
  Future<void> _pick() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.value ?? DateTime.now(),
      firstDate: DateTime(_firstYear),
      lastDate: DateTime(_lastYear),
    );
    if (picked != null) widget.onChanged(picked);
  }

  // RQ-OBJ-001 / RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    final showClear = widget.onCleared != null && widget.value != null;
    return TextField(
      controller: _controller,
      readOnly: true,
      onTap: _pick,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: showClear
            ? IconButton(
                icon: const Icon(Icons.clear),
                tooltip: context.l10n.itemFormClearDate,
                onPressed: widget.onCleared,
              )
            : const Icon(Icons.calendar_today),
      ),
    );
  }
}
