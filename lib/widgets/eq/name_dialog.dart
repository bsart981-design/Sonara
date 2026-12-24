import 'package:flutter/material.dart';

/// Asks for a name. Returns null when cancelled.
Future<String?> showNameDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String okLabel,
  required String cancelLabel,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _NameDialog(
      title: title,
      hint: hint,
      okLabel: okLabel,
      cancelLabel: cancelLabel,
      initial: initial,
    ),
  );
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String okLabel;
  final String cancelLabel;
  final String initial;

  const _NameDialog({
    required this.title,
    required this.hint,
    required this.okLabel,
    required this.cancelLabel,
    required this.initial,
  });

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _c.text.trim();
    if (text.isNotEmpty) Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLength: 24,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.okLabel)),
      ],
    );
  }
}
