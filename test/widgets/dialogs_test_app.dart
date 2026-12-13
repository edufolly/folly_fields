import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

/// App whose home holds a nested [Navigator] showing a second page.
///
/// Dialogs open on the root navigator, so a dialog that pops the nested
/// navigator by mistake closes [secondPage] instead of itself.
class DialogsTestApp extends StatelessWidget {
  static const String firstPage = 'First page';
  static const String secondPage = 'Second page';

  final GlobalKey<NavigatorState> nestedKey;

  const DialogsTestApp({required this.nestedKey, super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      FollyMessages.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: const <Locale>[Locale('pt', 'BR')],
    locale: const Locale('pt', 'BR'),
    home: Navigator(
      key: nestedKey,
      onGenerateInitialRoutes: (_, _) => <Route<void>>[
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text(firstPage)),
        ),
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text(secondPage)),
        ),
      ],
    ),
  );
}
