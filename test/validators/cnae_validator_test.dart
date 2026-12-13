import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/cnae_validator.dart';

void main() {
  final CnaeValidator validator = CnaeValidator();

  group('CnaeValidator', () {
    test('uses the number keyboard', () {
      expect(validator.keyboard, TextInputType.number);
    });

    final Map<String?, bool> isValid = <String?, bool>{
      null: false,
      '': false,
      '6201-5/01': true,
      '6201501': true,
      '6201-5/0': false,
      '62015011': false,
    };

    for (final MapEntry<String?, bool> e in isValid.entries) {
      test('isValid(${e.key}) is ${e.value}', () {
        expect(validator.isValid(e.key), e.value);
        expect(
          validator.valid(e.key),
          e.value ? isNull : FollyMessages.ptBR.cnaeRequired,
        );
        expect(validator.parse(e.key), e.value ? e.key : isNull);
      });
    }

    final Map<String?, String?> format = <String?, String?>{
      null: null,
      '6201501': '6201-5/01',
      '6201-5/01': '6201-5/01',
      '62': '62',
    };

    for (final MapEntry<String?, String?> e in format.entries) {
      test('format(${e.key}) is ${e.value}', () {
        expect(validator.format(e.key), e.value);
      });
    }

    test('strip keeps only the digits', () {
      expect(validator.strip('6201-5/01'), '6201501');
      expect(validator.strip(null), isNull);
    });

    test('masks typed digits', () {
      final TextInputFormatter mask = validator.inputFormatters!.single;

      final TextEditingValue value = mask.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '6201501',
          selection: TextSelection.collapsed(offset: 7),
        ),
      );

      expect(value.text, '6201-5/01');
    });
  });
}
