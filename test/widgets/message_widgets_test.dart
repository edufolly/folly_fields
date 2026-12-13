import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/widgets/error_message.dart';
import 'package:folly_fields/widgets/waiting_message.dart';
import 'package:material_ui/material_ui.dart';

import '../fields/field_test_app.dart';

void main() {
  group('ErrorMessage', () {
    testWidgets('shows the default message in the app language', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const FieldTestApp(child: ErrorMessage()));
      expect(find.text('Ocorreu um erro.'), findsOneWidget);
      expect(find.byIcon(Icons.info), findsOneWidget);

      await tester.pumpWidget(
        const FieldTestApp(locale: Locale('en'), child: ErrorMessage()),
      );
      await tester.pump();
      expect(find.text('An error occurred.'), findsOneWidget);
    });

    testWidgets('shows the error and a custom icon', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const FieldTestApp(
          child: ErrorMessage(error: 'Sem conexão', icon: Icons.wifi_off),
        ),
      );

      expect(find.text('Sem conexão'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    });
  });

  group('WaitingMessage', () {
    testWidgets('shows a progress indicator and the message', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const FieldTestApp(child: WaitingMessage()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Aguarde...'), findsOneWidget);

      await tester.pumpWidget(
        const FieldTestApp(child: WaitingMessage(message: 'Salvando')),
      );

      expect(find.text('Salvando'), findsOneWidget);
    });
  });
}
