import 'dart:async';

import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class FollyDialogs {
  static Future<void> dialogMessage({
    required BuildContext context,
    required String? message,
    String? title,
    String? buttonText,
    String? defaultMessage,
    bool scrollable = false,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final FollyMessages messages = FollyMessages.of(context);

        return AlertDialog(
          title: Text(title ?? messages.dialogTitle),
          content: SelectableText(
            message ?? defaultMessage ?? messages.errorDefault,
          ),
          scrollable: scrollable,
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                buttonText ?? MaterialLocalizations.of(context).okButtonLabel,
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<String> dialogText({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    String startString = '',
    TextInputType keyboardType = TextInputType.text,
    bool scrollable = false,
  }) async {
    String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => _TextDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        startString: startString,
        keyboardType: keyboardType,
        scrollable: scrollable,
      ),
    );

    return value ?? '';
  }

  static Future<bool> yesNoDialog({
    required BuildContext context,
    required String message,
    String? title,
    String? affirmative,
    String? negative,
    bool marked = false,
    bool scrollable = false,
  }) async {
    bool? value = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final FollyMessages messages = FollyMessages.of(context);

        final Widget aff = _button(
          context: context,
          label: affirmative ?? messages.dialogYes,
          result: true,
          highlighted: marked,
        );

        final Widget neg = _button(
          context: context,
          label: negative ?? messages.dialogNo,
          result: false,
          highlighted: !marked,
        );

        return AlertDialog(
          title: Text(title ?? messages.dialogTitle),
          content: SelectableText(message),
          scrollable: scrollable,
          actions: <Widget>[neg, aff],
        );
      },
    );

    return value ?? false;
  }

  /// A dialog button that pops the dialog's own route with [result].
  static Widget _button({
    required BuildContext context,
    required String label,
    required bool result,
    required bool highlighted,
  }) {
    void pop() => Navigator.of(context).pop(result);

    return highlighted
        ? ElevatedButton(onPressed: pop, child: Text(label))
        : TextButton(onPressed: pop, child: Text(label));
  }
}

/// Owns the [TextEditingController] of [FollyDialogs.dialogText], so it is
/// disposed only after the dialog route is gone.
class _TextDialog extends StatefulWidget {
  final String title;
  final String message;
  final String? confirmLabel;
  final String? cancelLabel;
  final String startString;
  final TextInputType keyboardType;
  final bool scrollable;

  const _TextDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.startString,
    required this.keyboardType,
    required this.scrollable,
  });

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.startString)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.startString.length,
        );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );

    return AlertDialog(
      title: Text(widget.title),
      scrollable: widget.scrollable,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
            child: SelectableText(
              widget.message,
              style: const TextStyle(fontSize: 18),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _controller,
              keyboardType: widget.keyboardType,
              autofocus: true,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel ?? localizations.cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.confirmLabel ?? localizations.okButtonLabel),
        ),
      ],
    );
  }
}
