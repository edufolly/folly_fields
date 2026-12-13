import 'package:material_ui/material_ui.dart';

class FieldTestApp extends StatelessWidget {
  final Widget child;

  const FieldTestApp({required this.child, super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const <Locale>[Locale('pt', 'BR')],
    locale: const Locale('pt', 'BR'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}
