import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/controllers/choice_chip_field_controller.dart';
import 'package:folly_fields/controllers/color_editing_controller.dart';
import 'package:folly_fields/controllers/date_editing_controller.dart';
import 'package:folly_fields/controllers/date_time_editing_controller.dart';
import 'package:folly_fields/controllers/decimal_editing_controller.dart';
import 'package:folly_fields/controllers/dropdown_editing_controller.dart';
import 'package:folly_fields/controllers/icon_data_external_field_controller.dart';
import 'package:folly_fields/controllers/integer_editing_controller.dart';
import 'package:folly_fields/controllers/list_field_controller.dart';
import 'package:folly_fields/controllers/time_editing_controller.dart';
import 'package:folly_fields/fields/choice_chip_field.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:material_ui/material_ui.dart';

/// Counts how many times [listenable] notifies while [action] runs.
int notifications(Listenable listenable, void Function() action) {
  int count = 0;
  void listener() => count++;
  listenable.addListener(listener);
  action();
  listenable.removeListener(listener);
  return count;
}

void main() {
  group('Text controllers convert between text and value', () {
    test('DateEditingController', () {
      final DateEditingController controller = DateEditingController(
        value: DateTime(2026, 12, 13),
      );
      addTearDown(controller.dispose);

      expect(controller.text, '13/12/2026');
      expect(controller.data, DateTime(2026, 12, 13));

      controller.data = DateTime(2000, 1, 2);
      expect(controller.text, '02/01/2000');

      controller.text = '31/02/2000';
      expect(controller.data, isNull, reason: 'invalid date');

      controller.data = null;
      expect(controller.text, '');
      expect(controller.data, isNull);
    });

    test('DateTimeEditingController', () {
      final DateTimeEditingController controller = DateTimeEditingController(
        value: DateTime(2026, 12, 13, 14, 5),
      );
      addTearDown(controller.dispose);

      expect(controller.text, '13/12/2026 14:05');
      expect(controller.data, DateTime(2026, 12, 13, 14, 5));
    });

    test('TimeEditingController', () {
      final TimeEditingController controller = TimeEditingController(
        value: const TimeOfDay(hour: 9, minute: 5),
      );
      addTearDown(controller.dispose);

      expect(controller.text, '09:05');
      expect(controller.data, const TimeOfDay(hour: 9, minute: 5));

      controller.text = '25:00';
      expect(controller.data, isNull);
    });

    test('ColorEditingController', () {
      final ColorEditingController controller = ColorEditingController(
        color: const Color(0xFF2196F3),
      );
      addTearDown(controller.dispose);

      expect(controller.text, 'FF2196F3');
      expect(controller.data, const Color(0xFF2196F3));
      expect(controller.pickerColor.value, const Color(0xFF2196F3));

      controller.data = null;
      expect(controller.text, '');
    });

    test('DecimalEditingController', () {
      final DecimalEditingController controller = DecimalEditingController(
        Decimal(precision: 2, intValue: 123456),
      );
      addTearDown(controller.dispose);

      expect(controller.text, '1.234,56');
      expect(controller.intValue, 123456);
      expect(controller.doubleValue, 1234.56);

      controller.intValue = 5;
      expect(controller.text, '0,05');

      controller.doubleValue = 10;
      expect(controller.decimal, Decimal(precision: 2, intValue: 1000));
    });

    test('IntegerEditingController', () {
      final IntegerEditingController controller = IntegerEditingController(
        value: 42,
      );
      addTearDown(controller.dispose);

      expect(controller.text, '42');
      expect(controller.integer, 42);

      controller.integer = null;
      expect(controller.text, '');
      expect(controller.integer, isNull);

      controller.text = '-';
      expect(controller.integer, isNull);

      controller.text = '99999999999999999999999';
      expect(controller.integer, isNull);

      controller.text = '10000000000000000000000';
      expect(controller.integer, isNull);
    });
  });

  group('Value controllers', () {
    test('ChoiceChipFieldController notifies when items change', () {
      final ChoiceChipFieldController<int> controller =
          ChoiceChipFieldController<int>(
            items: <int, ChipEntry>{1: const ChipEntry('One')},
            value: <int>{1},
          );
      addTearDown(controller.dispose);

      expect(
        notifications(
          controller,
          () => controller.items = <int, ChipEntry>{2: const ChipEntry('Two')},
        ),
        1,
      );
      expect(controller.items!.keys, <int>[2]);

      final ChoiceChipFieldController<int> copy =
          ChoiceChipFieldController<int>.fromValue(controller);
      addTearDown(copy.dispose);
      expect(copy.items, controller.items);
      expect(copy.value, <int>{1});
    });

    test('DropdownEditingController builds menu items', () {
      final DropdownEditingController<int, Text> controller =
          DropdownEditingController<int, Text>(
            items: <int, Text>{1: const Text('One'), 2: const Text('Two')},
            value: 2,
          );
      addTearDown(controller.dispose);

      final List<DropdownMenuItem<int>> items = controller.getDropdownItems();
      expect(items.map((DropdownMenuItem<int> item) => item.value), <int>[
        1,
        2,
      ]);

      expect(
        notifications(
          controller,
          () => controller.items = <int, Text>{3: const Text('Three')},
        ),
        1,
      );

      final DropdownEditingController<int, Text> copy =
          DropdownEditingController<int, Text>.fromValue(controller);
      addTearDown(copy.dispose);
      expect(copy.value, 2);
      expect(copy.items!.keys, <int>[3]);
    });

    test('ListFieldController and IconDataExternalFieldController copy', () {
      final ListFieldController<String> list = ListFieldController<String>(
        value: <String>['a'],
      );
      addTearDown(list.dispose);
      final ListFieldController<String> listCopy =
          ListFieldController<String>.fromValue(list);
      addTearDown(listCopy.dispose);
      expect(listCopy.value, <String>['a']);
      expect(ListFieldController<String>().value, isEmpty);

      final IconDataExternalFieldController icon =
          IconDataExternalFieldController(value: Icons.add);
      addTearDown(icon.dispose);
      final IconDataExternalFieldController iconCopy =
          IconDataExternalFieldController.fromValue(icon);
      addTearDown(iconCopy.dispose);
      expect(iconCopy.value, Icons.add);
    });
  });
}
