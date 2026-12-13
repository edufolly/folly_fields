import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/controllers/choice_chip_field_controller.dart';
import 'package:folly_fields/controllers/dropdown_editing_controller.dart';
import 'package:folly_fields/controllers/icon_data_external_field_controller.dart';
import 'package:folly_fields/controllers/list_field_controller.dart';
import 'package:folly_fields/fields/bool_field.dart';
import 'package:folly_fields/fields/choice_chip_field.dart';
import 'package:folly_fields/fields/dropdown_field.dart';
import 'package:folly_fields/fields/icon_data_field.dart';
import 'package:folly_fields/fields/list_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

/// Pumps [field] in a [Form]. Pumping again with the same field type updates
/// the field instead of creating a new one.
Future<GlobalKey<FormState>> _pumpForm(
  WidgetTester tester,
  Widget field,
) async {
  await tester.pumpWidget(
    FieldTestApp(
      child: Form(key: _formKey, child: field),
    ),
  );

  return _formKey;
}

Future<bool> _validate(
  WidgetTester tester,
  GlobalKey<FormState> formKey,
) async {
  final bool valid = formKey.currentState!.validate();
  await tester.pump();
  return valid;
}

const Map<int, Text> _items = <int, Text>{1: Text('One'), 2: Text('Two')};

const Map<int, ChipEntry> _chips = <int, ChipEntry>{
  1: ChipEntry('One'),
  2: ChipEntry('Two'),
};

IconDataField _iconField({
  IconDataExternalFieldController? controller,
  bool required = true,
  bool enabled = true,
  IconData? initialValue,
  ValueChanged<IconData?>? onChanged,
  FormFieldValidator<IconData>? validator,
}) => IconDataField(
  label: 'Icon',
  controller: controller,
  required: required,
  enabled: enabled,
  initialValue: initialValue,
  onChanged: onChanged,
  validator: validator,
  iconLabel: (IconData icon) => 'icon ${icon.codePoint}',
  selection: (BuildContext context, IconData? value) async => Icons.star,
);

void main() {
  const FollyMessages messages = FollyMessages.ptBR;

  group('required', () {
    final Map<String, Widget Function({required bool required})> fields =
        <String, Widget Function({required bool required})>{
          'DropdownField': ({required bool required}) =>
              DropdownField<int, Text>(
                label: 'Dropdown',
                items: _items,
                required: required,
              ),
          'ChoiceChipField': ({required bool required}) => ChoiceChipField<int>(
            label: 'Chips',
            items: _chips,
            required: required,
          ),
          'ListField': ({required bool required}) =>
              ListField<String>(label: 'List', required: required),
          'IconDataField': _iconField,
        };

    for (final MapEntry<String, Widget Function({required bool required})> entry
        in fields.entries) {
      testWidgets('${entry.key} required and empty shows fieldRequired', (
        WidgetTester tester,
      ) async {
        final GlobalKey<FormState> formKey = await _pumpForm(
          tester,
          entry.value(required: true),
        );

        expect(await _validate(tester, formKey), isFalse);
        expect(find.text(messages.fieldRequired), findsOneWidget);
      });

      testWidgets('${entry.key} not required is valid when empty', (
        WidgetTester tester,
      ) async {
        final GlobalKey<FormState> formKey = await _pumpForm(
          tester,
          entry.value(required: false),
        );

        expect(await _validate(tester, formKey), isTrue);
      });
    }

    testWidgets('BoolField never fails required', (WidgetTester tester) async {
      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        BoolField(label: 'Bool'),
      );

      expect(await _validate(tester, formKey), isTrue);
    });

    testWidgets('the user validator runs after the required check', (
      WidgetTester tester,
    ) async {
      final List<int?> calls = <int?>[];

      final GlobalKey<FormState> formKey = await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          items: _items,
          validator: (int? value) {
            calls.add(value);
            return value == 2 ? 'no two' : null;
          },
        ),
      );

      expect(await _validate(tester, formKey), isFalse);
      expect(calls, isEmpty);

      await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          items: _items,
          controller: DropdownEditingController<int, Text>(value: 2),
          validator: (int? value) {
            calls.add(value);
            return value == 2 ? 'no two' : null;
          },
        ),
      );

      expect(await _validate(tester, formKey), isFalse);
      expect(find.text('no two'), findsOneWidget);
      expect(calls, <int?>[2]);
    });
  });

  group('disabled', () {
    final Map<String, Widget Function(void Function() onCall)> fields =
        <String, Widget Function(void Function() onCall)>{
          'DropdownField': (void Function() onCall) => DropdownField<int, Text>(
            label: 'Dropdown',
            items: _items,
            enabled: false,
            validator: (_) {
              onCall();
              return 'error';
            },
            onSaved: (_) => onCall(),
          ),
          'ChoiceChipField': (void Function() onCall) => ChoiceChipField<int>(
            label: 'Chips',
            items: _chips,
            enabled: false,
            validator: (_) {
              onCall();
              return 'error';
            },
            onSaved: (_) => onCall(),
          ),
          'ListField': (void Function() onCall) => ListField<String>(
            label: 'List',
            enabled: false,
            validator: (_) {
              onCall();
              return 'error';
            },
            onSaved: (_) => onCall(),
          ),
          'IconDataField': (void Function() onCall) => IconDataField(
            label: 'Icon',
            enabled: false,
            iconLabel: (IconData icon) => icon.codePoint.toString(),
            selection: (_, _) async => null,
            validator: (_) {
              onCall();
              return 'error';
            },
            onSaved: (_) => onCall(),
          ),
          'BoolField': (void Function() onCall) => BoolField(
            label: 'Bool',
            enabled: false,
            validator: (_) {
              onCall();
              return 'error';
            },
            onSaved: (_) => onCall(),
          ),
        };

    for (final MapEntry<String, Widget Function(void Function() onCall)> entry
        in fields.entries) {
      testWidgets('${entry.key} disabled has no validator and no onSaved', (
        WidgetTester tester,
      ) async {
        int calls = 0;

        final GlobalKey<FormState> formKey = await _pumpForm(
          tester,
          entry.value(() => calls++),
        );

        expect(await _validate(tester, formKey), isTrue);
        formKey.currentState!.save();
        expect(calls, 0);
      });
    }
  });

  group('onChanged', () {
    testWidgets('DropdownField calls onChanged for user and controller', (
      WidgetTester tester,
    ) async {
      final DropdownEditingController<int, Text> controller =
          DropdownEditingController<int, Text>(items: _items);
      addTearDown(controller.dispose);

      final List<int?> changes = <int?>[];

      await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          controller: controller,
          onChanged: changes.add,
          // Fails for 2: onChanged must still be called.
          validator: (int? value) => value == 2 ? 'no two' : null,
          autoValidateMode: AutovalidateMode.always,
        ),
      );

      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two').last);
      await tester.pumpAndSettle();

      expect(changes, <int?>[2]);

      controller.value = 1;
      await tester.pump();

      expect(changes, <int?>[2, 1]);
    });

    testWidgets('BoolField calls onChanged for tap and controller', (
      WidgetTester tester,
    ) async {
      final ValueNotifier<bool> controller = ValueNotifier<bool>(false);
      addTearDown(controller.dispose);

      final List<bool> changes = <bool>[];

      await _pumpForm(
        tester,
        BoolField(
          label: 'Bool',
          controller: controller,
          onChanged: changes.add,
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(changes, <bool>[true]);
      expect(controller.value, isTrue);

      controller.value = false;
      await tester.pump();

      expect(changes, <bool>[true, false]);
    });

    testWidgets('IconDataField calls onChanged for selection and controller', (
      WidgetTester tester,
    ) async {
      final IconDataExternalFieldController controller =
          IconDataExternalFieldController();
      addTearDown(controller.dispose);

      final List<IconData?> changes = <IconData?>[];

      await _pumpForm(
        tester,
        _iconField(controller: controller, onChanged: changes.add),
      );

      await tester.tap(find.byType(InputDecorator));
      await tester.pumpAndSettle();

      expect(changes, <IconData?>[Icons.star]);
      expect(controller.value, Icons.star);

      controller.value = Icons.home;
      await tester.pump();

      expect(changes, <IconData?>[Icons.star, Icons.home]);
    });

    testWidgets('ListField calls onChanged for add button and controller', (
      WidgetTester tester,
    ) async {
      final ListFieldController<String> controller =
          ListFieldController<String>();
      addTearDown(controller.dispose);

      final List<List<String>> changes = <List<String>>[];

      await _pumpForm(
        tester,
        ListField<String>(
          label: 'List',
          controller: controller,
          onChanged: changes.add,
          addButtonOnTap: (_, List<String> data) async => <String>[
            ...data,
            'b',
            'a',
          ],
          sort: (String a, String b) => a.compareTo(b),
        ),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(changes, <List<String>>[
        <String>['a', 'b'],
      ]);
      expect(controller.value, <String>['a', 'b']);
      expect(find.text('a'), findsOneWidget);

      controller.value = <String>['c'];
      await tester.pump();

      expect(changes.last, <String>['c']);
      expect(find.text('c'), findsOneWidget);
      expect(find.text('a'), findsNothing);
    });
  });

  testWidgets('ChoiceChipField calls onChanged for tap and controller', (
    WidgetTester tester,
  ) async {
    final ChoiceChipFieldController<int> controller =
        ChoiceChipFieldController<int>(items: _chips);
    addTearDown(controller.dispose);

    final List<(int?, bool)> changes = <(int?, bool)>[];

    await _pumpForm(
      tester,
      ChoiceChipField<int>(
        label: 'Chips',
        controller: controller,
        multiple: true,
        onChanged: (int? value, {required bool selected}) =>
            changes.add((value, selected)),
      ),
    );

    await tester.tap(find.text('One'));
    await tester.pump();

    expect(changes, <(int?, bool)>[(1, true)]);
    expect(controller.value, <int>{1});

    controller.value = <int>{2};
    await tester.pump();

    expect(changes, <(int?, bool)>[(1, true), (1, false), (2, true)]);
  });

  testWidgets('BoolField swaps focus nodes at runtime', (
    WidgetTester tester,
  ) async {
    final FocusNode a = FocusNode();
    final FocusNode b = FocusNode();
    addTearDown(a.dispose);
    addTearDown(b.dispose);

    Future<void> pump(FocusNode? focusNode) =>
        _pumpForm(tester, BoolField(label: 'Bool', focusNode: focusNode));

    await pump(a);
    await pump(null);
    expect(tester.takeException(), isNull);
    await pump(b);
    expect(tester.takeException(), isNull);

    b.requestFocus();
    await tester.pump();
    expect(b.hasFocus, isTrue);
    expect(a.hasFocus, isFalse);
  });

  group('swapping controllers', () {
    testWidgets('BoolField', (WidgetTester tester) async {
      final ValueNotifier<bool> a = ValueNotifier<bool>(false);
      final ValueNotifier<bool> b = ValueNotifier<bool>(true);
      final ValueNotifier<bool> c = ValueNotifier<bool>(false);
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(c.dispose);

      final List<bool> changes = <bool>[];

      Future<void> pump(ValueNotifier<bool>? controller) => _pumpForm(
        tester,
        BoolField(
          label: 'Bool',
          controller: controller,
          onChanged: changes.add,
        ),
      );

      bool switchValue() => tester.widget<Switch>(find.byType(Switch)).value;

      await pump(a);
      expect(switchValue(), isFalse);

      await pump(b);
      expect(tester.takeException(), isNull);
      expect(switchValue(), isTrue);

      a.value = true;
      b.value = false;
      await tester.pump();
      expect(switchValue(), isFalse);
      expect(changes, <bool>[false]);

      await pump(null);
      expect(tester.takeException(), isNull);
      expect(switchValue(), isFalse);

      b.value = true;
      await tester.pump();
      expect(switchValue(), isFalse);

      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(switchValue(), isTrue);

      await pump(c);
      expect(tester.takeException(), isNull);
      expect(switchValue(), isFalse);

      c.value = true;
      await tester.pump();
      expect(switchValue(), isTrue);
      expect(changes.last, isTrue);
    });

    testWidgets('IconDataField', (WidgetTester tester) async {
      final IconDataExternalFieldController a = IconDataExternalFieldController(
        value: Icons.add,
      );
      final IconDataExternalFieldController b = IconDataExternalFieldController(
        value: Icons.home,
      );
      final IconDataExternalFieldController c =
          IconDataExternalFieldController();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(c.dispose);

      final List<IconData?> changes = <IconData?>[];

      Future<void> pump(IconDataExternalFieldController? controller) =>
          _pumpForm(
            tester,
            _iconField(controller: controller, onChanged: changes.add),
          );

      String label(IconData icon) => 'icon ${icon.codePoint}';

      await pump(a);
      expect(find.text(label(Icons.add)), findsOneWidget);

      await pump(b);
      expect(tester.takeException(), isNull);
      expect(find.text(label(Icons.home)), findsOneWidget);

      a.value = Icons.abc;
      b.value = Icons.star;
      await tester.pump();
      expect(find.text(label(Icons.star)), findsOneWidget);
      expect(changes, <IconData?>[Icons.star]);

      await pump(null);
      expect(tester.takeException(), isNull);
      expect(find.text(label(Icons.star)), findsOneWidget);

      b.value = Icons.abc;
      await tester.pump();
      expect(find.text(label(Icons.star)), findsOneWidget);

      await pump(c);
      expect(tester.takeException(), isNull);
      expect(find.text(label(Icons.star)), findsNothing);

      c.value = Icons.home;
      await tester.pump();
      expect(find.text(label(Icons.home)), findsOneWidget);
      expect(changes.last, Icons.home);
    });

    testWidgets('ListField', (WidgetTester tester) async {
      final ListFieldController<String> a = ListFieldController<String>(
        value: <String>['a'],
      );
      final ListFieldController<String> b = ListFieldController<String>(
        value: <String>['b'],
      );
      final ListFieldController<String> c = ListFieldController<String>(
        value: <String>['c'],
      );
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(c.dispose);

      final List<List<String>> changes = <List<String>>[];

      Future<void> pump(ListFieldController<String>? controller) => _pumpForm(
        tester,
        ListField<String>(
          label: 'List',
          controller: controller,
          onChanged: changes.add,
        ),
      );

      await pump(a);
      expect(find.text('a'), findsOneWidget);

      await pump(b);
      expect(tester.takeException(), isNull);
      expect(find.text('b'), findsOneWidget);

      a.value = <String>['x'];
      b.value = <String>['b2'];
      await tester.pump();
      expect(find.text('b2'), findsOneWidget);
      expect(changes, <List<String>>[
        <String>['b2'],
      ]);

      await pump(null);
      expect(tester.takeException(), isNull);
      expect(find.text('b2'), findsOneWidget);

      b.value = <String>['y'];
      await tester.pump();
      expect(find.text('b2'), findsOneWidget);

      await pump(c);
      expect(tester.takeException(), isNull);
      expect(find.text('c'), findsOneWidget);

      c.value = <String>['c2'];
      await tester.pump();
      expect(find.text('c2'), findsOneWidget);
      expect(changes.last, <String>['c2']);
    });

    testWidgets('DropdownField', (WidgetTester tester) async {
      final DropdownEditingController<int, Text> a =
          DropdownEditingController<int, Text>(value: 1);
      final DropdownEditingController<int, Text> b =
          DropdownEditingController<int, Text>(value: 2);
      final DropdownEditingController<int, Text> c =
          DropdownEditingController<int, Text>();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(c.dispose);

      final List<int?> changes = <int?>[];

      Future<void> pump(DropdownEditingController<int, Text>? controller) =>
          _pumpForm(
            tester,
            DropdownField<int, Text>(
              label: 'Dropdown',
              items: _items,
              controller: controller,
              onChanged: changes.add,
            ),
          );

      int? selected() => tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .value;

      await pump(a);
      expect(selected(), 1);

      await pump(b);
      expect(tester.takeException(), isNull);
      expect(selected(), 2);

      a.value = 2;
      b.value = 1;
      await tester.pump();
      expect(selected(), 1);
      expect(changes, <int?>[1]);

      await pump(null);
      expect(tester.takeException(), isNull);
      expect(selected(), 1);

      b.value = 2;
      await tester.pump();
      expect(selected(), 1);

      await pump(c);
      expect(tester.takeException(), isNull);
      expect(selected(), isNull);

      c.value = 2;
      await tester.pump();
      expect(selected(), 2);
      expect(changes.last, 2);
    });
  });

  group('items', () {
    testWidgets('DropdownField picks up new items after a rebuild', (
      WidgetTester tester,
    ) async {
      await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          items: const <int, Text>{1: Text('One')},
          initialValue: 1,
        ),
      );

      await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          items: const <int, Text>{1: Text('One'), 3: Text('Three')},
          initialValue: 1,
        ),
      );

      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();

      expect(find.text('Three'), findsWidgets);

      await tester.tap(find.text('Three').last);
      await tester.pumpAndSettle();

      // The new items lack the current value: no assertion, shown empty.
      await _pumpForm(
        tester,
        DropdownField<int, Text>(
          label: 'Dropdown',
          items: const <int, Text>{1: Text('One')},
          initialValue: 1,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
            .value,
        isNull,
      );
    });

    testWidgets('ChoiceChipField picks up new items and handles null items', (
      WidgetTester tester,
    ) async {
      final ChoiceChipFieldController<int> controller =
          ChoiceChipFieldController<int>();
      addTearDown(controller.dispose);

      await _pumpForm(
        tester,
        ChoiceChipField<int>(label: 'Chips', controller: controller),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(FilterChip), findsNothing);

      await _pumpForm(
        tester,
        ChoiceChipField<int>(label: 'Chips', items: _chips),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Two'), findsOneWidget);

      await _pumpForm(
        tester,
        ChoiceChipField<int>(
          label: 'Chips',
          items: const <int, ChipEntry>{3: ChipEntry('Three')},
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Two'), findsNothing);
      expect(find.text('Three'), findsOneWidget);
    });
  });
}
