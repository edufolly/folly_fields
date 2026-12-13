import 'dart:async';

import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class CircularWaiting {
  final BuildContext context;
  final bool barrierDismissible;
  final StreamController<Map<String, dynamic>> _streamController =
      StreamController<Map<String, dynamic>>();

  String? _message;
  String? subtitle;
  double? value;

  bool _closeable = false;
  bool _show = false;
  bool _alreadyPopped = false;
  BuildContext? _dialogContext;

  CircularWaiting(
    this.context, {
    this.barrierDismissible = false,
    this._message,
    this.subtitle,
  }) {
    _closeable = barrierDismissible;
    _send();
  }

  /// The text under the spinner. Without one, [FollyMessages.waiting], read
  /// when the dialog shows, so the constructor may run in `initState`.
  String get message => _message ?? FollyMessages.of(context).waiting;

  set message(String value) => _message = value;

  void show() {
    if (_show) return;

    _show = true;
    _alreadyPopped = false;

    showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        _dialogContext = context;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, _) {
            if (didPop || _alreadyPopped || !_closeable) return;

            _alreadyPopped = true;
            Navigator.of(context).pop();
          },
          child: Dialog(
            child: StreamBuilder<Map<String, dynamic>>(
              stream: _streamController.stream,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<Map<String, dynamic>> snapshot,
                  ) {
                    String msg = message;
                    String? sub = subtitle;
                    double? dbl;

                    if (snapshot.hasData) {
                      msg = snapshot.data!['message'] as String? ?? message;
                      sub = snapshot.data!['subtitle'] as String?;
                      dbl = snapshot.data!['value'] as double?;
                    }

                    return Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          CircularProgressIndicator(value: dbl),
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Column(
                              children: <Widget>[
                                Text(msg, style: const TextStyle(fontSize: 20)),
                                if (sub != null && sub.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      sub,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
            ),
          ),
        );
      },
    ).whenComplete(_closed);
  }

  /// Runs however the dialog was closed: [close], the barrier or the back
  /// button.
  void _closed() {
    _show = false;
    _dialogContext = null;
    _streamController.close();
  }

  void close() {
    final BuildContext? dialogContext = _dialogContext;

    if (!_show || _alreadyPopped || dialogContext == null) return;

    _alreadyPopped = true;
    _closeable = true;

    if (dialogContext.mounted) Navigator.of(dialogContext).pop();
  }

  void sendMessage(String msg) {
    message = msg;
    _send();
  }

  void sendSubtitle(String? sub) {
    subtitle = sub;
    _send();
  }

  void sendValue(double dbl) {
    value = dbl;
    _send();
  }

  void _send() {
    if (!_streamController.isClosed) {
      _streamController.add(<String, dynamic>{
        'message': _message,
        'subtitle': subtitle,
        'value': value,
      });
    }
  }
}
