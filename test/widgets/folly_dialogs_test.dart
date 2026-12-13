import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/widgets/folly_dialogs.dart';
import 'package:material_ui/material_ui.dart';

import 'dialogs_test_app.dart';

void main() {
  late GlobalKey<NavigatorState> nestedKey;

  BuildContext pageContext(WidgetTester tester) =>
      tester.element(find.text(DialogsTestApp.secondPage));

  setUp(() => nestedKey = GlobalKey<NavigatorState>());

  for (final bool marked in <bool>[true, false]) {
    for (final bool answer in <bool>[true, false]) {
      testWidgets('yesNoDialog (marked: $marked) answers $answer and closes '
          'only itself from a nested navigator', (WidgetTester tester) async {
        await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

        final Future<bool> result = FollyDialogs.yesNoDialog(
          context: pageContext(tester),
          message: 'Continuar?',
          marked: marked,
        );
        await tester.pumpAndSettle();

        expect(find.text('Atenção'), findsOneWidget);

        await tester.tap(find.text(answer ? 'Sim' : 'Não'));
        await tester.pumpAndSettle();

        expect(await result, answer);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(DialogsTestApp.secondPage), findsOneWidget);
      });
    }
  }

  testWidgets('dialogText returns the typed text', (WidgetTester tester) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final Future<String> result = FollyDialogs.dialogText(
      context: pageContext(tester),
      title: 'Nome',
      message: 'Informe o nome',
      startString: 'Ana',
    );
    await tester.pumpAndSettle();

    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Ana');
    expect(field.controller!.selection.end, 3);

    await tester.enterText(find.byType(TextField), 'Beatriz');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(await result, 'Beatriz');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(DialogsTestApp.secondPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dialogText returns empty text when cancelled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final Future<String> result = FollyDialogs.dialogText(
      context: pageContext(tester),
      title: 'Nome',
      message: 'Informe o nome',
      startString: 'Ana',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(await result, '');
    expect(tester.takeException(), isNull);
  });
}
