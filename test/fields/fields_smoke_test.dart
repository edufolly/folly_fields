import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/all_fields.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

void main() {
  testWidgets('Common fields build inside a material_ui app', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FieldTestApp(
        child: Form(
          child: Column(
            children: <Widget>[
              const StringField(label: 'String'),
              const DecimalField(label: 'Decimal'),
              IntegerField(label: 'Integer'),
              EmailField(label: 'Email'),
              CpfField(label: 'CPF'),
              const PasswordVisibleField(label: 'Password'),
              BoolField(label: 'Bool'),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('String'), findsOneWidget);
    expect(find.text('Bool'), findsOneWidget);
  });

  testWidgets('DateField opens the date picker', (WidgetTester tester) async {
    await tester.pumpWidget(
      FieldTestApp(
        child: DateField(label: 'Date', initialValue: DateTime(2026, 12, 13)),
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('TimeField opens the time picker', (WidgetTester tester) async {
    await tester.pumpWidget(
      const FieldTestApp(
        child: TimeField(
          label: 'Time',
          initialValue: TimeOfDay(hour: 10, minute: 30),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.access_time));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TimePickerDialog), findsOneWidget);
  });
}
