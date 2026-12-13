// Behavior battery (P16): every behavior of the "Comportamento padrão" sheet
// that applies to all fields is checked against every field at once.

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/all_fields.dart';
import 'package:folly_fields/util/credit_card_type.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

/// What a case builds: a field with these settings.
class _Args {
  final bool? required;
  final bool enabled;
  final Widget? labelWidget;
  final void Function(Object? value) onSaved;

  const _Args({
    required this.onSaved,
    this.required,
    this.enabled = true,
    this.labelWidget,
  });

  String? get label => labelWidget == null ? 'Campo' : null;
}

class _Case {
  final String name;

  /// False when the field can never be empty (BoolField always has a value;
  /// DecimalField always shows at least 0,00).
  final bool canBeEmpty;

  final Widget Function(_Args args) build;

  const _Case(this.name, this.build, {this.canBeEmpty = true});
}

/// Builds a field that only differs by [required]: passing null keeps the
/// field's own default.
List<_Case> _cases() => <_Case>[
  _Case(
    'StringField',
    (_Args a) => a.required == null
        ? StringField(
            label: a.label,
            labelWidget: a.labelWidget,
            enabled: a.enabled,
            onSaved: a.onSaved,
          )
        : StringField(
            label: a.label,
            labelWidget: a.labelWidget,
            enabled: a.enabled,
            onSaved: a.onSaved,
            required: a.required!,
          ),
  ),
  _Case(
    'MultilineField',
    (_Args a) => MultilineField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'PasswordField',
    (_Args a) => PasswordField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'UppercaseField',
    (_Args a) => UppercaseField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'IntegerField',
    (_Args a) => IntegerField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'PasswordVisibleField',
    (_Args a) => PasswordVisibleField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'CreditCardCodeField',
    (_Args a) => CreditCardCodeField(
      creditCardType: CreditCardType.visa,
      label: a.label,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'CreditCardNumberField',
    (_Args a) => CreditCardNumberField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  for (final MapEntry<String, Widget Function(_Args a)> e
      in <String, Widget Function(_Args a)>{
        'CepField': (_Args a) => CepField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CestField': (_Args a) => CestField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CnaeField': (_Args a) => CnaeField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CnpjField': (_Args a) => CnpjField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CpfField': (_Args a) => CpfField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CpfCnpjField': (_Args a) => CpfCnpjField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'CreditCardExpirationField': (_Args a) => CreditCardExpirationField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'EmailField': (_Args a) => EmailField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'Ipv4Field': (_Args a) => Ipv4Field(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'LicencePlateField': (_Args a) => LicencePlateField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'MacAddressField': (_Args a) => MacAddressField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'MobilePhoneField': (_Args a) => MobilePhoneField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'NcmField': (_Args a) => NcmField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
        'PhoneField': (_Args a) => PhoneField(
          label: a.label,
          labelWidget: a.labelWidget,
          enabled: a.enabled,
          onSaved: a.onSaved,
          required: a.required ?? true,
        ),
      }.entries)
    _Case(e.key, e.value),
  _Case(
    'ColorField',
    (_Args a) => ColorField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'DateField',
    (_Args a) => DateField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'DateTimeField',
    (_Args a) => DateTimeField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'TimeField',
    (_Args a) => TimeField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'DecimalField',
    (_Args a) => DecimalField(
      initialValue: Decimal(precision: 2),
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
    canBeEmpty: false,
  ),
  _Case(
    'BoolField',
    (_Args a) => BoolField(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
    canBeEmpty: false,
  ),
  _Case(
    'ChoiceChipField',
    (_Args a) => ChoiceChipField<int>(
      items: const <int, ChipEntry>{1: ChipEntry('Um')},
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'DropdownField',
    (_Args a) => DropdownField<int, Text>(
      items: const <int, Text>{1: Text('Um')},
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'IconDataField',
    (_Args a) => IconDataField(
      iconLabel: (IconData icon) => icon.codePoint.toString(),
      selection: (BuildContext context, IconData? icon) async => null,
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
  _Case(
    'ListField',
    (_Args a) => ListField<String>(
      label: a.label,
      labelWidget: a.labelWidget,
      enabled: a.enabled,
      onSaved: a.onSaved,
      required: a.required ?? true,
    ),
  ),
];

bool _isEmpty(Object? value) =>
    value == null ||
    (value is String && value.isEmpty) ||
    (value is Iterable<dynamic> && value.isEmpty);

void main() {
  late GlobalKey<FormState> formKey;
  late List<Object?> saved;

  Future<void> pump(WidgetTester tester, _Case c, _Args args) =>
      tester.pumpWidget(
        FieldTestApp(
          child: Form(key: formKey, child: c.build(args)),
        ),
      );

  setUp(() {
    formKey = GlobalKey<FormState>();
    saved = <Object?>[];
  });

  final List<_Case> cases = _cases();

  test('covers every field exported by all_fields.dart', () {
    expect(cases.length, 32);
  });

  for (final _Case c in cases) {
    group(c.name, () {
      testWidgets('P10: labelWidget builds without assertion', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          c,
          _Args(onSaved: saved.add, labelWidget: const Text('Rótulo')),
        );

        expect(tester.takeException(), isNull);
        if (c.name != 'CreditCardCodeField') {
          expect(find.text('Rótulo'), findsOneWidget);
        }
      });

      if (c.canBeEmpty) {
        testWidgets('P2: required by default, so empty fails', (
          WidgetTester tester,
        ) async {
          await pump(tester, c, _Args(onSaved: saved.add));

          expect(formKey.currentState!.validate(), isFalse);
        });
      } else {
        testWidgets('P2: always has a value, so required never fails', (
          WidgetTester tester,
        ) async {
          await pump(tester, c, _Args(onSaved: saved.add));

          expect(formKey.currentState!.validate(), isTrue);
        });
      }

      testWidgets('P2/P7: not required and empty is valid, saves empty', (
        WidgetTester tester,
      ) async {
        await pump(tester, c, _Args(onSaved: saved.add, required: false));

        expect(formKey.currentState!.validate(), isTrue);

        formKey.currentState!.save();

        expect(saved, hasLength(1));
        if (c.canBeEmpty) {
          expect(_isEmpty(saved.single), isTrue, reason: '${saved.single}');
          if (saved.single is! Iterable<dynamic>) {
            expect(saved.single, isNull, reason: 'empty becomes null');
          }
        }
      });

      testWidgets('P15: disabled neither validates nor saves', (
        WidgetTester tester,
      ) async {
        await pump(tester, c, _Args(onSaved: saved.add, enabled: false));

        expect(formKey.currentState!.validate(), isTrue);

        formKey.currentState!.save();

        expect(saved, isEmpty);
      });
    });
  }
}
