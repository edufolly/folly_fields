import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/cest_validator.dart';

void main() {
  final CestValidator validator = CestValidator();

  group('CestValidator', () {
    test('uses the number keyboard', () {
      expect(validator.keyboard, TextInputType.number);
    });

    final Map<String?, bool> isValid = <String?, bool>{
      null: false,
      '': false,
      '28.038.00': true,
      '2803800': true,
      '28.038.0': false,
      '28.038.001': false,
      'ab.cde.fg': false,
    };

    for (final MapEntry<String?, bool> e in isValid.entries) {
      test('isValid(${e.key}) is ${e.value}', () {
        expect(validator.isValid(e.key), e.value);
        expect(
          validator.valid(e.key),
          e.value ? isNull : FollyMessages.ptBR.cestRequired,
        );
        expect(validator.parse(e.key), e.value ? e.key : isNull);
      });
    }

    final Map<String?, String?> format = <String?, String?>{
      null: null,
      '2803800': '28.038.00',
      '28.038.00': '28.038.00',
      '123': '123',
    };

    for (final MapEntry<String?, String?> e in format.entries) {
      test('format(${e.key}) is ${e.value}', () {
        expect(validator.format(e.key), e.value);
      });
    }

    test('strip keeps only the digits', () {
      expect(validator.strip('28.038.00'), '2803800');
      expect(validator.strip(null), isNull);
    });

    test('masks typed digits', () {
      final TextInputFormatter mask = validator.inputFormatters!.single;

      final TextEditingValue value = mask.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '2803800',
          selection: TextSelection.collapsed(offset: 7),
        ),
      );

      expect(value.text, '28.038.00');
    });
  });
}
