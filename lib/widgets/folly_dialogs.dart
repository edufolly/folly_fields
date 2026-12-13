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
    TextEditingController controller = TextEditingController()
      ..text = startString;

    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );

    String? value = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          scrollable: scrollable,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
                child: SelectableText(
                  message,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  autofocus: true,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                cancelLabel ??
                    MaterialLocalizations.of(context).cancelButtonLabel,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text(
                confirmLabel ?? MaterialLocalizations.of(context).okButtonLabel,
              ),
            ),
          ],
        );
      },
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
    final FollyMessages messages = FollyMessages.of(context);
    final String affirmativeLabel = affirmative ?? messages.dialogYes;
    final String negativeLabel = negative ?? messages.dialogNo;

    Widget aff;
    Widget neg;

    if (marked) {
      aff = ElevatedButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(affirmativeLabel),
      );

      neg = TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(negativeLabel),
      );
    } else {
      aff = TextButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(affirmativeLabel),
      );

      neg = ElevatedButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(negativeLabel),
      );
    }

    bool? value = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title ?? messages.dialogTitle),
        content: SelectableText(message),
        scrollable: scrollable,
        actions: <Widget>[neg, aff],
      ),
    );

    return value ?? false;
  }
}
