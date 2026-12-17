// RQ-OBJ-012 / RQ-OBJ-018 / DEC-SCR-010 / RQ-DSN-001
// Text field proposing suggestions (categories, rooms) while staying free text.
// Generated with Claude Code

import '../../../core/theme/design_tokens.dart';
import 'package:flutter/material.dart';

/// Maximum height of the suggestions list.
const double _optionsMaxHeight = SemanticTokens.layoutPopupMaxHeight;

/// Free-text field with an autocomplete suggestion list -- RQ-OBJ-018.
///
/// Owns its [TextEditingController]/[FocusNode], initialised once from
/// [initialText]. [onTouched] fires when the field loses focus (RQ-OBJ-012).
class AutocompleteTextField extends StatefulWidget {
  const AutocompleteTextField({
    super.key,
    required this.initialText,
    required this.label,
    required this.options,
    required this.onChanged,
    this.errorText,
    this.onTouched,
    this.textInputAction = TextInputAction.next,
  });

  final String initialText;
  final String label;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final VoidCallback? onTouched;
  final TextInputAction textInputAction;

  // RQ-OBJ-012 / RQ-OBJ-018
  @override
  State<AutocompleteTextField> createState() => _AutocompleteTextFieldState();
}

// RQ-OBJ-012 / RQ-OBJ-018
class _AutocompleteTextFieldState extends State<AutocompleteTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  final FocusNode _focusNode = FocusNode();

  // RQ-OBJ-012 / RQ-OBJ-018
  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  // RQ-OBJ-012 / RQ-OBJ-018
  void _onFocusChange() {
    if (!_focusNode.hasFocus) widget.onTouched?.call();
  }

  // RQ-OBJ-012 / RQ-OBJ-018
  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  // RQ-OBJ-012 / RQ-OBJ-018
  Iterable<String> _optionsFor(String query) {
    final q = query.trim().toLowerCase();
    return widget.options.where(
      (o) => q.isEmpty || o.toLowerCase().contains(q),
    );
  }

  // RQ-OBJ-012 / RQ-OBJ-018
  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (value) => _optionsFor(value.text),
      onSelected: widget.onChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: widget.errorText,
          ),
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: SemanticTokens.elevationRaised,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _optionsMaxHeight),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    title: Text(option),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
