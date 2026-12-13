import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/widgets/circular_waiting.dart';
import 'package:material_ui/material_ui.dart';

import 'dialogs_test_app.dart';

void main() {
  late GlobalKey<NavigatorState> nestedKey;

  BuildContext pageContext(WidgetTester tester) =>
      tester.element(find.text(DialogsTestApp.secondPage));

  setUp(() => nestedKey = GlobalKey<NavigatorState>());

  testWidgets('keeps the subtitle when the message changes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final CircularWaiting wait = CircularWaiting(
      pageContext(tester),
      message: 'Loading',
      subtitle: 'Step 1',
    )..show();
    await tester.pump();

    wait.sendMessage('Still loading');
    await tester.pump();

    expect(find.text('Still loading'), findsOneWidget);
    expect(find.text('Step 1'), findsOneWidget);

    wait.sendSubtitle('Step 2');
    await tester.pump();

    expect(find.text('Step 2'), findsOneWidget);

    wait.close();
    await tester.pumpAndSettle();
  });

  testWidgets('close pops only the dialog, even from a nested navigator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final CircularWaiting wait = CircularWaiting(pageContext(tester))..show();
    await tester.pump();

    expect(find.byType(Dialog), findsOneWidget);

    wait.close();
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text(DialogsTestApp.secondPage), findsOneWidget);

    // A second close does nothing.
    wait.close();
    await tester.pumpAndSettle();

    expect(find.text(DialogsTestApp.secondPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('close after a barrier dismiss keeps the page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final CircularWaiting wait = CircularWaiting(
      pageContext(tester),
      barrierDismissible: true,
    )..show();
    await tester.pump();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);

    wait.close();
    await tester.pumpAndSettle();

    expect(find.text(DialogsTestApp.secondPage), findsOneWidget);
    expect(nestedKey.currentState!.canPop(), isTrue);
  });

  testWidgets('the back button does not close a non dismissible dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DialogsTestApp(nestedKey: nestedKey));

    final CircularWaiting wait = CircularWaiting(pageContext(tester))..show();
    await tester.pump();

    await tester.binding.handlePopRoute();
    // The progress indicator never settles while the dialog is open.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(Dialog), findsOneWidget);

    wait.close();
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text(DialogsTestApp.secondPage), findsOneWidget);
  });

  testWidgets('can be created in initState without a message', (
    WidgetTester tester,
  ) async {
    CircularWaiting? wait;

    await tester.pumpWidget(
      MaterialApp(
        home: _InitStateWaiting(onInit: (CircularWaiting w) => wait = w),
      ),
    );

    expect(tester.takeException(), isNull);

    wait!.show();
    await tester.pump();

    expect(find.text('Aguarde...'), findsOneWidget);

    wait!.close();
    await tester.pumpAndSettle();
  });
}

class _InitStateWaiting extends StatefulWidget {
  final void Function(CircularWaiting wait) onInit;

  const _InitStateWaiting({required this.onInit});

  @override
  State<_InitStateWaiting> createState() => _InitStateWaitingState();
}

class _InitStateWaitingState extends State<_InitStateWaiting> {
  @override
  void initState() {
    super.initState();
    widget.onInit(CircularWaiting(context));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
