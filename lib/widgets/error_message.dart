import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class ErrorMessage extends StatelessWidget {
  final Object? error;
  final StackTrace? stackTrace;
  final IconData icon;

  const ErrorMessage({
    this.error,
    this.stackTrace,
    this.icon = Icons.info,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String message =
        error?.toString() ?? FollyMessages.of(context).errorDefault;

    debugPrintStack(label: message, stackTrace: stackTrace);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Padding(padding: const EdgeInsets.all(12), child: Icon(icon)),
        Center(child: Text(message)),
      ],
    );
  }
}
