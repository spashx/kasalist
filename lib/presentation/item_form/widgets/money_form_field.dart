// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / DEC-NFR-016
// Text field for a monetary amount with the inventory currency as suffix.
// Generated with Claude Code

import 'package:flutter/material.dart';

/// Amount input: decimal keyboard, currency code suffix -- RQ-OBJ-019.
///
/// Passes the raw text to [onChanged]; parsing and validation belong to the
/// controller (DEC-LNG-003). The controller is owned here and initialised once.
class MoneyFormField extends StatefulWidget {
  const MoneyFormField({
    super.key,
    required this.label,
    required this.initialText,
    required this.currencyCode,
    required this.onChanged,
    this.errorText,
    this.onTouched,
  });

  final String label;
  final String initialText;
  final String currencyCode;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final VoidCallback? onTouched;

  // RQ-OBJ-019
  @override
  State<MoneyFormField> createState() => _MoneyFormFieldState();
}

// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019
class _MoneyFormFieldState extends State<MoneyFormField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  // RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019
  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) {
        if (!focused) widget.onTouched?.call();
      },
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: widget.label,
          suffixText: widget.currencyCode,
          errorText: widget.errorText,
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        onChanged: widget.onChanged,
      ),
    );
  }
}
