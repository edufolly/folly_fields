import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/controllers/color_editing_controller.dart';
import 'package:folly_fields/controllers/date_editing_controller.dart';
import 'package:folly_fields/controllers/decimal_editing_controller.dart';
import 'package:folly_fields/fields/color_field.dart';
import 'package:folly_fields/fields/date_field.dart';
import 'package:folly_fields/fields/date_time_field.dart';
import 'package:folly_fields/fields/decimal_field.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/date_validator.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

/// Pumps [field] in a [Form]. Pumping again with the same field type updates
/// the field instead of creating a new one.
Future<GlobalKey<FormState>> _pumpForm(
  WidgetTester tester,
  Widget field,
) async {
  final GlobalKey<FormState> formKey = _formKey;

  await tester.pumpWidget(
    FieldTestApp(
      child: Form(key: formKey, child: field),
    ),
  );

  return formKey;
}

Future<bool> _validate(
  WidgetTester tester,
  GlobalKey<FormState> formKey,
) async {
  final bool valid = formKey.currentState!.validate();
  await tester.pump();
  return valid;
}

String _text(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

MaterialLocalizations _material(WidgetTester tester, Finder finder) =>
    MaterialLocalizations.of(tester.element(finder));

void main() {
  const FollyMessages messages = FollyMessages.ptBR;

  group('required and validation order', () {
    testWidgets('DateField required and empty shows the date message', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        const DateField(label: 'Date'),
      );

      expect(await _validate(tester, formKey), isFalse);
      expect(find.text(messages.dateRequired), findsOneWidget);
    });

    testWidgets('DecimalField required and empty shows fieldRequired', (
      WidgetTester tester,
    ) async {
      final DecimalEditingController controller = DecimalEditingController(
        Decimal(precision: 2),
      );
      addTearDown(controller.dispose);

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DecimalField(label: 'Decimal', controller: controller),
      );

      // Typing never empties a DecimalField: the formatter rewrites it to
      // 0,00. Only the controller (or the clear button) can.
      expect(await _validate(tester, formKey), isTrue);

      controller.data = null;
      await tester.pump();

      expect(await _validate(tester, formKey), isFalse);
      expect(find.text(messages.fieldRequired), findsOneWidget);
    });

    testWidgets('a field that is not required is valid when empty', (
      WidgetTester tester,
    ) async {
      bool called = false;

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          required: false,
          validator: (_) {
            called = true;
            return 'error';
          },
        ),
      );

      expect(await _validate(tester, formKey), isTrue);
      expect(called, isFalse);
    });

    testWidgets('a disabled field has no validator and no onSaved', (
      WidgetTester tester,
    ) async {
      bool validated = false;
      bool saved = false;

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          enabled: false,
          validator: (_) {
            validated = true;
            return 'error';
          },
          onSaved: (_) => saved = true,
        ),
      );

      expect(await _validate(tester, formKey), isTrue);
      formKey.currentState!.save();
      expect(validated, isFalse);
      expect(saved, isFalse);
    });

    testWidgets('the user validator runs only after the conversion', (
      WidgetTester tester,
    ) async {
      final List<DateTime?> calls = <DateTime?>[];

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          validator: (DateTime? value) {
            calls.add(value);
            return null;
          },
        ),
      );

      await tester.enterText(find.byType(TextField), '32/13/2026');
      await tester.pump();

      final String? message = DateValidator().valid('32/13/2026');
      expect(message, isNotNull);

      expect(await _validate(tester, formKey), isFalse);
      expect(find.text(message!), findsOneWidget);
      expect(calls, isEmpty);

      // The mask rejects replacing a full text at once.
      await tester.enterText(find.byType(TextField), '');
      await tester.enterText(find.byType(TextField), '13/12/2026');
      await tester.pump();
      expect(_text(tester), '13/12/2026');

      expect(await _validate(tester, formKey), isTrue);
      expect(calls, <DateTime?>[DateTime(2026, 12, 13)]);
    });

    testWidgets('onSaved receives the typed value, null when empty', (
      WidgetTester tester,
    ) async {
      final List<DateTime?> saved = <DateTime?>[];

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          required: false,
          initialValue: DateTime(2026, 12, 13),
          onSaved: saved.add,
        ),
      );

      formKey.currentState!.save();
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      formKey.currentState!.save();

      expect(saved, <DateTime?>[DateTime(2026, 12, 13), null]);
    });
  });

  group('onChanged, cancel and clear', () {
    testWidgets('DateField onChanged for picker, clear and controller', (
      WidgetTester tester,
    ) async {
      final DateEditingController controller = DateEditingController(
        value: DateTime(2026, 12, 13),
      );
      addTearDown(controller.dispose);

      final List<DateTime?> changes = <DateTime?>[];

      await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          controller: controller,
          required: false,
          onChanged: changes.add,
        ),
      );

      // Picker.
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pump();
      await tester.tap(
        find.text(
          _material(tester, find.byType(DatePickerDialog)).okButtonLabel,
        ),
      );
      await tester.pumpAndSettle();

      expect(changes, <DateTime?>[DateTime(2026, 12, 15)]);
      expect(_text(tester), '15/12/2026');

      // Clear button.
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(changes, <DateTime?>[DateTime(2026, 12, 15), null]);
      expect(_text(tester), isEmpty);

      // Controller.
      controller.data = DateTime(2025, 1, 2);
      await tester.pump();

      expect(changes, <DateTime?>[
        DateTime(2026, 12, 15),
        null,
        DateTime(2025, 1, 2),
      ]);
    });

    testWidgets('DateField cancel keeps the value', (
      WidgetTester tester,
    ) async {
      final List<DateTime?> changes = <DateTime?>[];

      await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          initialValue: DateTime(2026, 12, 13),
          onChanged: changes.add,
        ),
      );

      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(
          _material(tester, find.byType(DatePickerDialog)).cancelButtonLabel,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsNothing);
      expect(_text(tester), '13/12/2026');
      expect(changes, isEmpty);
    });

    testWidgets('the clear button clears and is hidden when required', (
      WidgetTester tester,
    ) async {
      await _pumpForm(
        tester,
        DateField(label: 'Date', initialValue: DateTime(2026, 12, 13)),
      );

      expect(find.byIcon(Icons.clear), findsNothing);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          required: false,
          initialValue: DateTime(2026, 12, 13),
        ),
      );

      expect(find.byIcon(Icons.clear), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(_text(tester), isEmpty);
      expect(find.byIcon(Icons.clear), findsNothing);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('the clear button works alone on a DecimalField', (
      WidgetTester tester,
    ) async {
      final List<Decimal?> changes = <Decimal?>[];

      await _pumpForm(
        tester,
        DecimalField(
          label: 'Decimal',
          required: false,
          initialValue: Decimal(precision: 2, doubleValue: 1.5),
          onChanged: changes.add,
        ),
      );

      expect(_text(tester), '1,50');

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(_text(tester), isEmpty);
      expect(changes, <Decimal?>[null]);
      expect(find.byIcon(Icons.clear), findsNothing);
    });

    testWidgets('ColorField "Limpar" clears the field', (
      WidgetTester tester,
    ) async {
      final List<Color?> changes = <Color?>[];

      await _pumpForm(
        tester,
        ColorField(
          label: 'Color',
          required: false,
          initialValue: Colors.red,
          onChanged: changes.add,
        ),
      );

      await tester.tap(find.byIcon(Icons.palette));
      await tester.pumpAndSettle();
      await tester.tap(find.text(messages.colorPickerClear));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(_text(tester), isEmpty);
      expect(changes, <Color?>[null]);
    });

    testWidgets('ColorField cancel keeps the value; required has no clear', (
      WidgetTester tester,
    ) async {
      await _pumpForm(
        tester,
        ColorField(label: 'Color', initialValue: Colors.red),
      );

      await tester.tap(find.byIcon(Icons.palette));
      await tester.pumpAndSettle();

      expect(find.text(messages.colorPickerClear), findsNothing);

      await tester.tap(
        find.text(
          _material(tester, find.byType(AlertDialog)).cancelButtonLabel,
        ),
      );
      await tester.pumpAndSettle();

      expect(_text(tester), 'FFF44336');
    });

    testWidgets('ColorField OK keeps a value set by the controller', (
      WidgetTester tester,
    ) async {
      final ColorEditingController controller = ColorEditingController(
        color: Colors.red,
      );
      addTearDown(controller.dispose);

      await _pumpForm(
        tester,
        ColorField(label: 'Color', controller: controller),
      );

      controller.data = Colors.blue;
      await tester.pump();

      await tester.tap(find.byIcon(Icons.palette));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(_material(tester, find.byType(AlertDialog)).okButtonLabel),
      );
      await tester.pumpAndSettle();

      expect(controller.data?.toARGB32(), Colors.blue.toARGB32());
    });
  });

  group('date range', () {
    testWidgets('DateField with a range in the past opens the picker', (
      WidgetTester tester,
    ) async {
      await _pumpForm(
        tester,
        DateField(
          label: 'Date',
          firstDate: DateTime(2000),
          lastDate: DateTime(2000, 12, 31),
        ),
      );

      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('DateTimeField with a value after the range opens the picker', (
      WidgetTester tester,
    ) async {
      await _pumpForm(
        tester,
        DateTimeField(
          label: 'Date',
          initialValue: DateTime(2026, 12, 13, 10, 30),
          firstDate: DateTime(2000),
          lastDate: DateTime(2000, 12, 31),
        ),
      );

      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });

  testWidgets('DateField swaps external controllers at runtime', (
    WidgetTester tester,
  ) async {
    final DateEditingController a = DateEditingController(
      value: DateTime(2026, 1, 5),
    );
    final DateEditingController b = DateEditingController(
      value: DateTime(2026, 2, 2),
    );
    final DateEditingController c = DateEditingController(
      value: DateTime(2026, 3, 3),
    );
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    addTearDown(c.dispose);

    final List<DateTime?> changes = <DateTime?>[];

    Future<void> pump(DateEditingController? controller) => _pumpForm(
      tester,
      DateField(label: 'Date', controller: controller, onChanged: changes.add),
    );

    await pump(a);
    expect(_text(tester), '05/01/2026');

    // External to external.
    await pump(b);
    expect(tester.takeException(), isNull);
    expect(_text(tester), '02/02/2026');

    a.data = DateTime(2026, 1, 9);
    b.data = DateTime(2026, 2, 9);
    await tester.pump();
    expect(_text(tester), '09/02/2026');
    expect(changes, <DateTime?>[DateTime(2026, 2, 9)]);

    // External to none: keeps the text.
    await pump(null);
    expect(tester.takeException(), isNull);
    expect(_text(tester), '09/02/2026');

    b.data = DateTime(2026, 2, 10);
    await tester.pump();
    expect(_text(tester), '09/02/2026');

    // None to external.
    await pump(c);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(_text(tester), '03/03/2026');

    c.data = DateTime(2026, 3, 9);
    await tester.pump();
    expect(_text(tester), '09/03/2026');
    expect(changes.last, DateTime(2026, 3, 9));
  });

  testWidgets('DateField swaps focus nodes at runtime', (
    WidgetTester tester,
  ) async {
    final FocusNode a = FocusNode();
    final FocusNode b = FocusNode();
    addTearDown(a.dispose);
    addTearDown(b.dispose);

    Future<void> pump(FocusNode? focusNode) =>
        _pumpForm(tester, DateField(label: 'Date', focusNode: focusNode));

    await pump(a);
    await pump(null);
    expect(tester.takeException(), isNull);
    await pump(b);
    expect(tester.takeException(), isNull);

    b.requestFocus();
    await tester.pump();
    expect(b.hasFocus, isTrue);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode, b);
  });
}
