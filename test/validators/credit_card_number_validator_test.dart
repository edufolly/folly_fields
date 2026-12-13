import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/credit_card_type.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/credit_card_number_validator.dart';

void main() {
  group('CreditCardNumberValidator', () {
    test('uses the number keyboard', () {
      expect(CreditCardNumberValidator().keyboard, TextInputType.number);
    });

    final Map<String, CreditCardType> valid = <String, CreditCardType>{
      '4111 1111 1111 1111': CreditCardType.visa,
      '5555 5555 5555 4444': CreditCardType.mastercard,
      '3782 822463 10005': CreditCardType.amex,
    };

    for (final MapEntry<String, CreditCardType> e in valid.entries) {
      test('${e.value.brand} ${e.key} is valid', () {
        expect(CreditCardType.detectType(e.key), e.value);

        final CreditCardNumberValidator validator = CreditCardNumberValidator(
          type: e.value,
        );

        expect(validator.isValid(e.key), isTrue);
        expect(validator.valid(e.key), isNull);
        expect(validator.parse(e.key), e.key);
      });
    }

    final Map<String?, CreditCardType> invalid = <String?, CreditCardType>{
      null: CreditCardType.visa,
      '': CreditCardType.visa,
      '4111 1111 1111 1112': CreditCardType.visa, // Luhn
      '4111 1111 1111': CreditCardType.visa, // length
      '5555 5555 5555 4440': CreditCardType.mastercard, // Luhn
    };

    for (final MapEntry<String?, CreditCardType> e in invalid.entries) {
      test('${e.value.brand} ${e.key} is invalid', () {
        final CreditCardNumberValidator validator = CreditCardNumberValidator(
          type: e.value,
        );

        expect(validator.isValid(e.key), isFalse);
        expect(
          validator.valid(e.key),
          FollyMessages.ptBR.creditCardNumberRequired,
        );
        expect(validator.parse(e.key), isNull);
      });
    }

    test('format and strip keep only the digits', () {
      final CreditCardNumberValidator validator = CreditCardNumberValidator();

      expect(validator.format('4111 1111 1111 1111'), '4111111111111111');
      expect(validator.strip('4111 1111 1111 1111'), '4111111111111111');
    });

    test('changing the type changes the mask', () {
      final CreditCardNumberValidator validator = CreditCardNumberValidator(
        type: CreditCardType.visa,
      );

      TextEditingValue type(String text) =>
          validator.inputFormatters!.single.formatEditUpdate(
            TextEditingValue.empty,
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            ),
          );

      expect(type('4111111111111111').text, '4111 1111 1111 1111');

      validator.type = CreditCardType.amex;

      expect(validator.type, CreditCardType.amex);
      expect(type('378282246310005').text, '3782 822463 10005');
    });
  });
}
