import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/cnpj_validator.dart';
import 'package:folly_fields/validators/cpf_cnpj_validator.dart';
import 'package:folly_fields/validators/cpf_validator.dart';

void main() {
  final CpfCnpjValidator validator = CpfCnpjValidator();

  group('CpfCnpjValidator', () {
    test('uses the number keyboard', () {
      expect(validator.keyboard, TextInputType.number);
    });

    final Map<String?, bool> isValid = <String?, bool>{
      null: false,
      '': false,
      '529.982.247-25': true,
      '52998224725': true,
      '529.982.247-26': false,
      '111.111.111-11': false,
      '11.222.333/0001-81': true,
      '11222333000181': true,
      '11.222.333/0001-82': false,
      '123': false,
    };

    for (final MapEntry<String?, bool> e in isValid.entries) {
      test('isValid(${e.key}) is ${e.value}', () {
        expect(validator.isValid(e.key), e.value);
        expect(
          validator.valid(e.key),
          e.value ? isNull : FollyMessages.ptBR.cpfCnpjRequired,
        );
      });
    }

    test('accepts generated documents', () {
      for (int i = 0; i < 50; i++) {
        expect(validator.isValid(CpfValidator.generate()), isTrue);
        expect(validator.isValid(CnpjValidator.generate(format: true)), isTrue);
      }
    });

    test('formats as CPF up to 11 digits and as CNPJ above', () {
      expect(validator.format('52998224725'), '529.982.247-25');
      expect(validator.format('11222333000181'), '11.222.333/0001-81');
      expect(validator.format(null), isNull);
    });

    test('strips the mask', () {
      expect(validator.strip('11.222.333/0001-81'), '11222333000181');
    });

    test('switches the mask by length', () {
      final TextInputFormatter mask = validator.inputFormatters!.single;

      TextEditingValue type(String text) => mask.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );

      expect(type('52998224725').text, '529.982.247-25');
      expect(type('11222333000181').text, '11.222.333/0001-81');
    });
  });
}
