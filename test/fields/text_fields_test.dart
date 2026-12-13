import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/all_fields.dart';
import 'package:folly_fields/util/credit_card_type.dart';
import 'package:folly_fields/util/folly_format.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/cpf_validator.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

const String visa = '4111111111111111';
const String mastercard = '5555555555554444';
const String amex = '378282246310005';

Future<GlobalKey<FormState>> pumpField(
  WidgetTester tester,
  Widget field,
) async {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  await tester.pumpWidget(
    FieldTestApp(
      child: Form(key: formKey, child: field),
    ),
  );

  return formKey;
}

/// Validates the form and returns the error of the only text field.
Future<String?> validate(
  WidgetTester tester,
  GlobalKey<FormState> formKey,
) async {
  formKey.currentState!.validate();
  await tester.pump();

  return tester
      .state<FormFieldState<String>>(find.byType(TextFormField))
      .errorText;
}

class Saved<T> {
  bool called = false;
  T? value;

  void call(T? newValue) {
    called = true;
    value = newValue;
  }
}

void main() {
  group('StringField', () {
    testWidgets('required and empty shows fieldRequired', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        const StringField(label: 'Name'),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.fieldRequired,
      );
    });

    testWidgets('blank counts as empty', (WidgetTester tester) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        const StringField(label: 'Name'),
      );

      await tester.enterText(find.byType(TextFormField), '   ');

      expect(
        await validate(tester, formKey),
        FollyMessages.current.fieldRequired,
      );
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        StringField(
          label: 'Name',
          required: false,
          validator: (String? value) => 'never',
          onSaved: saved.call,
        ),
      );

      await tester.enterText(find.byType(TextFormField), '  ');

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('a validator cannot accept a required empty field', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        StringField(label: 'Name', validator: (String? value) => null),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.fieldRequired,
      );
    });

    testWidgets('validator, onChanged and onSaved get the trimmed value', (
      WidgetTester tester,
    ) async {
      List<String?> validated = <String?>[];
      List<String?> changed = <String?>[];
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        StringField(
          label: 'Name',
          validator: (String? value) {
            validated.add(value);
            return value == 'bad' ? 'Bad' : null;
          },
          onChanged: changed.add,
          onSaved: saved.call,
        ),
      );

      await tester.enterText(find.byType(TextFormField), ' bad ');
      expect(await validate(tester, formKey), 'Bad');

      await tester.enterText(find.byType(TextFormField), ' good ');
      expect(await validate(tester, formKey), isNull);

      await tester.enterText(find.byType(TextFormField), '');

      expect(validated, <String?>['bad', 'good']);
      expect(changed, <String?>['bad', 'good', null]);

      await tester.enterText(find.byType(TextFormField), ' ok ');
      formKey.currentState!.save();
      expect(saved.value, 'ok');
    });

    testWidgets('disabled has no error and does not save', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        StringField(
          label: 'Name',
          enabled: false,
          validator: (String? value) => 'never',
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });
  });

  group('CpfField', () {
    testWidgets('required and empty shows the CPF message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF'),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.cpfRequired,
      );
    });

    testWidgets('validatorMessage is used for the empty message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', validatorMessage: 'Custom'),
      );

      expect(await validate(tester, formKey), 'Custom');
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', required: false, onSaved: saved.call),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('an invalid CPF shows the built-in message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF'),
      );

      await tester.enterText(find.byType(TextFormField), '11111111111');

      expect(
        await validate(tester, formKey),
        FollyMessages.current.cpfRequired,
      );
    });

    testWidgets('a validator returning null replaces the built-in rule', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', validator: (String? value) => null),
      );

      await tester.enterText(find.byType(TextFormField), '11111111111');

      expect(await validate(tester, formKey), isNull);
    });

    testWidgets('a validator returning a message replaces the built-in rule', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', validator: (String? value) => 'X'),
      );

      await tester.enterText(
        find.byType(TextFormField),
        CpfValidator.generate(),
      );

      expect(await validate(tester, formKey), 'X');
    });

    testWidgets('a validator cannot accept a required empty field', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', validator: (String? value) => null),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.cpfRequired,
      );
    });

    testWidgets('onChanged and onSaved get the digits', (
      WidgetTester tester,
    ) async {
      String cpf = CpfValidator.generate();
      List<String?> changed = <String?>[];
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', onChanged: changed.add, onSaved: saved.call),
      );

      await tester.enterText(find.byType(TextFormField), cpf);

      expect(find.text(CpfValidator.formatDigits(cpf)), findsOneWidget);
      expect(changed.last, cpf);

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.value, cpf);

      await tester.enterText(find.byType(TextFormField), '');
      expect(changed.last, isNull);
    });

    testWidgets('disabled has no error and does not save', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CpfField(label: 'CPF', enabled: false, onSaved: saved.call),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });
  });

  group('EmailField', () {
    testWidgets('required and empty shows the e-mail message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        EmailField(label: 'E-mail'),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.emailRequired,
      );
    });

    testWidgets('an invalid e-mail shows the e-mail message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        EmailField(label: 'E-mail'),
      );

      await tester.enterText(find.byType(TextFormField), 'not an e-mail');

      expect(
        await validate(tester, formKey),
        FollyMessages.current.emailRequired,
      );
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        EmailField(label: 'E-mail', required: false, onSaved: saved.call),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('a valid e-mail is saved', (WidgetTester tester) async {
      Saved<String> saved = Saved<String>();
      List<String?> changed = <String?>[];

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        EmailField(
          label: 'E-mail',
          onSaved: saved.call,
          onChanged: changed.add,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'a@b.com');

      expect(await validate(tester, formKey), isNull);
      expect(changed.last, 'a@b.com');

      formKey.currentState!.save();
      expect(saved.value, 'a@b.com');
    });
  });

  group('CreditCardNumberField', () {
    testWidgets('required and empty shows the card number message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        const CreditCardNumberField(label: 'Card'),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.creditCardNumberRequired,
      );
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardNumberField(
          label: 'Card',
          required: false,
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('a validator replaces the built-in rule', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardNumberField(
          label: 'Card',
          validator: (String? value) => null,
        ),
      );

      await tester.enterText(find.byType(TextFormField), '1234');

      expect(await validate(tester, formKey), isNull);
    });

    testWidgets('onChanged and onSaved get the digits', (
      WidgetTester tester,
    ) async {
      List<String?> changed = <String?>[];
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardNumberField(
          label: 'Card',
          onChanged: changed.add,
          onSaved: saved.call,
        ),
      );

      await tester.enterText(find.byType(TextFormField), visa);

      expect(find.text('4111 1111 1111 1111'), findsOneWidget);
      expect(changed.last, visa);
      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.value, visa);
    });

    testWidgets('a validator cannot accept a required empty field', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardNumberField(
          label: 'Card',
          validator: (String? value) => null,
        ),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.creditCardNumberRequired,
      );
    });

    testWidgets('disabled has no error and does not save', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardNumberField(
          label: 'Card',
          enabled: false,
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });

    testWidgets('keyboard suggestions and autocorrect are off', (
      WidgetTester tester,
    ) async {
      await pumpField(tester, const CreditCardNumberField(label: 'Card'));

      TextField textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.autocorrect, isFalse);
      expect(textField.enableSuggestions, isFalse);
    });

    testWidgets('swapping controllers keeps listening to the current one', (
      WidgetTester tester,
    ) async {
      TextEditingController a = TextEditingController();
      TextEditingController b = TextEditingController();
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      List<CreditCardType> types = <CreditCardType>[];

      Future<void> pumpWith(TextEditingController? controller) async {
        await tester.pumpWidget(
          FieldTestApp(
            child: CreditCardNumberField(
              label: 'Card',
              controller: controller,
              onTypeChange: types.add,
            ),
          ),
        );
        await tester.pump();
      }

      // The mask formatter diffs the new text against the old one, so the
      // field is cleared before typing a whole number.
      Future<void> type(String number) async {
        await tester.enterText(find.byType(TextFormField), '');
        await tester.enterText(find.byType(TextFormField), number);
      }

      await pumpWith(a);
      await type(visa);
      expect(types.last, CreditCardType.visa);

      // External to external.
      await pumpWith(b);
      expect(types.last, CreditCardType.unknown);
      await type(mastercard);
      expect(types.last, CreditCardType.mastercard);
      expect(b.text, '5555 5555 5555 4444');
      expect(a.text, '4111 1111 1111 1111');

      types.clear();
      a.text = '';
      await tester.pump();
      expect(types, isEmpty);

      // External to internal: keeps the text.
      await pumpWith(null);
      expect(find.text('5555 5555 5555 4444'), findsOneWidget);
      await type(visa);
      expect(types.last, CreditCardType.visa);
      expect(find.text('4111 1111 1111 1111'), findsOneWidget);
      expect(b.text, '5555 5555 5555 4444');

      // Internal to external: disposes the internal one.
      await pumpWith(b);
      expect(types.last, CreditCardType.mastercard);
      await type(visa);
      expect(types.last, CreditCardType.visa);
      expect(b.text, '4111 1111 1111 1111');

      await tester.pumpWidget(const SizedBox.shrink());

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
    'CreditCardNumberField swapping to a longer card keeps the mask in sync',
    (WidgetTester tester) async {
      TextEditingController a = TextEditingController();
      TextEditingController b = TextEditingController.fromValue(
        const TextEditingValue(
          text: '4111 1111 1111 1111',
          selection: TextSelection.collapsed(offset: 19),
        ),
      );
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      List<CreditCardType> types = <CreditCardType>[];

      Future<void> pumpWith(TextEditingController controller) async {
        await tester.pumpWidget(
          FieldTestApp(
            child: CreditCardNumberField(
              label: 'Card',
              controller: controller,
              onTypeChange: types.add,
            ),
          ),
        );
        await tester.pump();
      }

      await pumpWith(a);
      await tester.enterText(find.byType(TextFormField), amex);
      expect(types.last, CreditCardType.amex);

      await pumpWith(b);
      expect(types.last, CreditCardType.visa);

      // Backspace at the end.
      await tester.showKeyboard(find.byType(TextFormField));
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '4111 1111 1111 111',
          selection: TextSelection.collapsed(offset: 18),
        ),
      );
      await tester.pump();

      expect(b.text, '4111 1111 1111 111');
      expect(tester.takeException(), isNull);
    },
  );

  group('CreditCardCodeField', () {
    String message(CreditCardType type) => follyFormat(
      FollyMessages.current.creditCardCodeRequired,
      <Object?>[type.code.name],
    );

    testWidgets('required and empty shows the code message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(creditCardType: CreditCardType.visa),
      );

      expect(await validate(tester, formKey), message(CreditCardType.visa));
    });

    testWidgets('an invalid code shows the code message', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(creditCardType: CreditCardType.visa),
      );

      await tester.enterText(find.byType(TextFormField), '1');

      expect(await validate(tester, formKey), message(CreditCardType.visa));
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(
          creditCardType: CreditCardType.visa,
          required: false,
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('a validator replaces the built-in rule', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(
          creditCardType: CreditCardType.visa,
          validator: (String? value) => null,
        ),
      );

      await tester.enterText(find.byType(TextFormField), '1');
      expect(await validate(tester, formKey), isNull);
    });

    testWidgets('a validator cannot accept a required empty field', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(
          creditCardType: CreditCardType.visa,
          validator: (String? value) => null,
        ),
      );

      expect(await validate(tester, formKey), message(CreditCardType.visa));
    });

    testWidgets('disabled has no error and does not save', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(
          creditCardType: CreditCardType.visa,
          enabled: false,
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });

    testWidgets('a valid code is saved and initialValue is shown', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();
      List<String?> changed = <String?>[];

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        CreditCardCodeField(
          creditCardType: CreditCardType.visa,
          initialValue: '987',
          onSaved: saved.call,
          onChanged: changed.add,
        ),
      );

      expect(find.text('987'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '123');
      expect(changed.last, '123');
      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.value, '123');
    });
  });

  group('IntegerField', () {
    testWidgets('required and empty shows fieldRequired', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        IntegerField(label: 'Integer', validator: (int? value) => null),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.fieldRequired,
      );
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<int> saved = Saved<int>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        IntegerField(label: 'Integer', required: false, onSaved: saved.call),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('validator, onChanged and onSaved get the integer', (
      WidgetTester tester,
    ) async {
      List<int?> validated = <int?>[];
      List<int?> changed = <int?>[];
      Saved<int> saved = Saved<int>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        IntegerField(
          label: 'Integer',
          validator: (int? value) {
            validated.add(value);
            return value! > 10 ? 'Too big' : null;
          },
          onChanged: changed.add,
          onSaved: saved.call,
        ),
      );

      await tester.enterText(find.byType(TextFormField), '42');
      expect(await validate(tester, formKey), 'Too big');

      await tester.enterText(find.byType(TextFormField), '-7');
      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.value, -7);

      await tester.enterText(find.byType(TextFormField), '');

      expect(validated, <int?>[42, -7]);
      expect(changed, <int?>[42, -7, null]);
    });

    testWidgets('disabled has no validator and does not save', (
      WidgetTester tester,
    ) async {
      Saved<int> saved = Saved<int>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        IntegerField(
          label: 'Integer',
          enabled: false,
          validator: (int? value) => 'never',
          onSaved: saved.call,
        ),
      );

      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).validator,
        isNull,
      );
      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });
  });

  group('PasswordVisibleField', () {
    testWidgets('required and empty shows fieldRequired', (
      WidgetTester tester,
    ) async {
      GlobalKey<FormState> formKey = await pumpField(
        tester,
        PasswordVisibleField(
          label: 'Password',
          validator: (String? value) => null,
        ),
      );

      expect(
        await validate(tester, formKey),
        FollyMessages.current.fieldRequired,
      );
    });

    testWidgets('not required and empty is valid and saves null', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        PasswordVisibleField(
          label: 'Password',
          required: false,
          validator: (String? value) => 'never',
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isTrue);
      expect(saved.value, isNull);
    });

    testWidgets('validator, onChanged and onSaved get the password', (
      WidgetTester tester,
    ) async {
      List<String?> changed = <String?>[];
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        PasswordVisibleField(
          label: 'Password',
          validator: (String? value) => value!.length < 4 ? 'Too short' : null,
          onChanged: changed.add,
          onSaved: saved.call,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'abc');
      expect(await validate(tester, formKey), 'Too short');

      await tester.enterText(find.byType(TextFormField), ' abcd');
      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.value, ' abcd');

      await tester.enterText(find.byType(TextFormField), '');
      expect(changed, <String?>['abc', ' abcd', null]);
    });

    testWidgets('disabled has no error and does not save', (
      WidgetTester tester,
    ) async {
      Saved<String> saved = Saved<String>();

      GlobalKey<FormState> formKey = await pumpField(
        tester,
        PasswordVisibleField(
          label: 'Password',
          enabled: false,
          onSaved: saved.call,
        ),
      );

      expect(await validate(tester, formKey), isNull);

      formKey.currentState!.save();
      expect(saved.called, isFalse);
    });
  });

  group('Keyboard suggestions', () {
    testWidgets('documents are off, free text is on', (
      WidgetTester tester,
    ) async {
      Future<TextField> textFieldOf(Widget field) async {
        await pumpField(tester, field);
        return tester.widget<TextField>(find.byType(TextField));
      }

      TextField cpf = await textFieldOf(CpfField(label: 'CPF'));
      expect(cpf.autocorrect, isFalse);
      expect(cpf.enableSuggestions, isFalse);

      TextField multiline = await textFieldOf(
        const MultilineField(label: 'Notes'),
      );
      expect(multiline.autocorrect, isTrue);
      expect(multiline.enableSuggestions, isTrue);

      TextField integer = await textFieldOf(IntegerField(label: 'Integer'));
      expect(integer.autocorrect, isFalse);
      expect(integer.enableSuggestions, isFalse);
    });
  });
}
