import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class FieldTestApp extends StatelessWidget {
  final Widget child;
  final Locale locale;

  const FieldTestApp({
    required this.child,
    this.locale = const Locale('pt', 'BR'),
    super.key,
  });

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      FollyMessages.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: const <Locale>[Locale('pt', 'BR'), Locale('en')],
    locale: locale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}
