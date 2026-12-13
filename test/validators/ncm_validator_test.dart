import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/ncm_validator.dart';

void main() {
  final NcmValidator validator = NcmValidator();

  group('NcmValidator', () {
    test('uses the number keyboard', () {
      expect(validator.keyboard, TextInputType.number);
    });

    final Map<String?, bool> isValid = <String?, bool>{
      null: false,
      '': false,
      '8471.30.12': true,
      '84713012': true,
      '8471.30.1': false,
      '847130123': false,
    };

    for (final MapEntry<String?, bool> e in isValid.entries) {
      test('isValid(${e.key}) is ${e.value}', () {
        expect(validator.isValid(e.key), e.value);
        expect(
          validator.valid(e.key),
          e.value ? isNull : FollyMessages.ptBR.ncmRequired,
        );
        expect(validator.parse(e.key), e.value ? e.key : isNull);
      });
    }

    final Map<String?, String?> format = <String?, String?>{
      null: null,
      '84713012': '8471.30.12',
      '8471.30.12': '8471.30.12',
      '8471': '8471',
    };

    for (final MapEntry<String?, String?> e in format.entries) {
      test('format(${e.key}) is ${e.value}', () {
        expect(validator.format(e.key), e.value);
      });
    }

    test('strip keeps only the digits', () {
      expect(validator.strip('8471.30.12'), '84713012');
      expect(validator.strip(null), isNull);
    });

    test('masks typed digits', () {
      final TextInputFormatter mask = validator.inputFormatters!.single;

      final TextEditingValue value = mask.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '84713012',
          selection: TextSelection.collapsed(offset: 8),
        ),
      );

      expect(value.text, '8471.30.12');
    });
  });
}
