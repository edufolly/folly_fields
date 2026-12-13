import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:folly_fields/validators/decimal_validator.dart';

void main() {
  _formatWithOtherPrecision();

  group('DecimalValidator parse', () {
    Map<String?, Decimal?> parseTests = <String?, Decimal?>{
      /// Zero
      null: null,
      // '': Decimal(precision: 4, doubleValue: 0),
      '': null,
      // ' ': Decimal(precision: 4, doubleValue: 0),
      ' ': null,
      'a': Decimal(precision: 4, doubleValue: 0),
      ',0': Decimal(precision: 4, doubleValue: 0),
      '-,0': Decimal(precision: 4, doubleValue: 0),
      '0': Decimal(precision: 4, doubleValue: 0),
      '0,0': Decimal(precision: 4, doubleValue: 0),
      '-0': Decimal(precision: 4, doubleValue: 0),
      '-0,0': Decimal(precision: 4, doubleValue: 0),
      ',00009': Decimal(precision: 4, doubleValue: 0),
      '-,00009': Decimal(precision: 4, doubleValue: 0),

      /// With Spaces
      ' -1': Decimal(precision: 4, doubleValue: -1),
      ' -1 ': Decimal(precision: 4, doubleValue: -1),
      ' -0,1': Decimal(precision: 4, doubleValue: -0.1),
      ' -0,1 ': Decimal(precision: 4, doubleValue: -0.1),

      /// Positive
      ',01': Decimal(precision: 4, doubleValue: 0.01),
      ',001': Decimal(precision: 4, doubleValue: 0.001),
      ',0001': Decimal(precision: 4, doubleValue: 0.0001),
      '0,1': Decimal(precision: 4, doubleValue: 0.1),
      '0,01': Decimal(precision: 4, doubleValue: 0.01),
      '0,001': Decimal(precision: 4, doubleValue: 0.001),
      '0,0001': Decimal(precision: 4, doubleValue: 0.0001),
      '0,00011': Decimal(precision: 4, doubleValue: 0.0001),
      '0,00015': Decimal(precision: 4, doubleValue: 0.0001),
      '0,00019': Decimal(precision: 4, doubleValue: 0.0001),
      '1,0000': Decimal(precision: 4, doubleValue: 1),
      '0,1000': Decimal(precision: 4, doubleValue: 0.1),
      '0,1100': Decimal(precision: 4, doubleValue: 0.11),
      '0,1110': Decimal(precision: 4, doubleValue: 0.111),
      '0,1111': Decimal(precision: 4, doubleValue: 0.1111),
      '0,11111': Decimal(precision: 4, doubleValue: 0.1111),
      '0,11115': Decimal(precision: 4, doubleValue: 0.1111),
      '0,11119': Decimal(precision: 4, doubleValue: 0.1111),
      '1': Decimal(precision: 4, doubleValue: 1),
      '1,0': Decimal(precision: 4, doubleValue: 1),
      '1,1': Decimal(precision: 4, doubleValue: 1.1),
      '1,01': Decimal(precision: 4, doubleValue: 1.01),
      '1,001': Decimal(precision: 4, doubleValue: 1.001),
      '1,0001': Decimal(precision: 4, doubleValue: 1.0001),
      '1,00001': Decimal(precision: 4, doubleValue: 1),
      '1,00005': Decimal(precision: 4, doubleValue: 1),
      '1,00009': Decimal(precision: 4, doubleValue: 1),
      '1,9999': Decimal(precision: 4, doubleValue: 1.9999),
      '11,9999': Decimal(precision: 4, doubleValue: 11.9999),
      '111,9999': Decimal(precision: 4, doubleValue: 111.9999),
      '1.111': Decimal(precision: 4, doubleValue: 1111),
      '1.111,9999': Decimal(precision: 4, doubleValue: 1111.9999),
      '1111,9999': Decimal(precision: 4, doubleValue: 1111.9999),
      '11.111,9999': Decimal(precision: 4, doubleValue: 11111.9999),
      '11111,9999': Decimal(precision: 4, doubleValue: 11111.9999),
      '111.111,9999': Decimal(precision: 4, doubleValue: 111111.9999),
      '111111,9999': Decimal(precision: 4, doubleValue: 111111.9999),
      '1.111.111,9999': Decimal(precision: 4, doubleValue: 1111111.9999),
      '1111111,9999': Decimal(precision: 4, doubleValue: 1111111.9999),
      '11.111.111,9999': Decimal(precision: 4, doubleValue: 11111111.9999),
      '11111111,9999': Decimal(precision: 4, doubleValue: 11111111.9999),
      '111.111.111,9999': Decimal(precision: 4, doubleValue: 111111111.9999),
      '111111111,9999': Decimal(precision: 4, doubleValue: 111111111.9999),
      '1.111.111.111,9999': Decimal(precision: 4, doubleValue: 1111111111.9999),
      '1111111111,9999': Decimal(precision: 4, doubleValue: 1111111111.9999),
      '11.111.111.111,9999': Decimal(
        precision: 4,
        doubleValue: 11111111111.9999,
      ),
      '11111111111,9999': Decimal(precision: 4, doubleValue: 11111111111.9999),
      '111.111.111.111,9999': Decimal(
        precision: 4,
        doubleValue: 111111111111.9999,
      ),
      '111111111111,9999': Decimal(
        precision: 4,
        doubleValue: 111111111111.9999,
      ),

      /// Negative
      '-,01': Decimal(precision: 4, doubleValue: -0.01),
      '-,001': Decimal(precision: 4, doubleValue: -0.001),
      '-,0001': Decimal(precision: 4, doubleValue: -0.0001),
      '-0,1': Decimal(precision: 4, doubleValue: -0.1),
      '-0,01': Decimal(precision: 4, doubleValue: -0.01),
      '-0,001': Decimal(precision: 4, doubleValue: -0.001),
      '-0,0001': Decimal(precision: 4, doubleValue: -0.0001),
      '-0,00011': Decimal(precision: 4, doubleValue: -0.0001),
      '-0,00015': Decimal(precision: 4, doubleValue: -0.0001),
      '-0,00019': Decimal(precision: 4, doubleValue: -0.0001),
      '-1,0000': Decimal(precision: 4, doubleValue: -1),
      '-0,1000': Decimal(precision: 4, doubleValue: -0.1),
      '-0,1100': Decimal(precision: 4, doubleValue: -0.11),
      '-0,1110': Decimal(precision: 4, doubleValue: -0.111),
      '-0,1111': Decimal(precision: 4, doubleValue: -0.1111),
      '-0,11111': Decimal(precision: 4, doubleValue: -0.1111),
      '-0,11115': Decimal(precision: 4, doubleValue: -0.1111),
      '-0,11119': Decimal(precision: 4, doubleValue: -0.1111),
      '-1': Decimal(precision: 4, doubleValue: -1),
      '-1,0': Decimal(precision: 4, doubleValue: -1),
      '-1,1': Decimal(precision: 4, doubleValue: -1.1),
      '-1,01': Decimal(precision: 4, doubleValue: -1.01),
      '-1,001': Decimal(precision: 4, doubleValue: -1.001),
      '-1,0001': Decimal(precision: 4, doubleValue: -1.0001),
      '-1,00001': Decimal(precision: 4, doubleValue: -1),
      '-1,00005': Decimal(precision: 4, doubleValue: -1),
      '-1,00009': Decimal(precision: 4, doubleValue: -1),
      '-1,9999': Decimal(precision: 4, doubleValue: -1.9999),
      '-11,9999': Decimal(precision: 4, doubleValue: -11.9999),
      '-111,9999': Decimal(precision: 4, doubleValue: -111.9999),
      '-1.111': Decimal(precision: 4, doubleValue: -1111),
      '-1.111,9999': Decimal(precision: 4, doubleValue: -1111.9999),
      '-1111,9999': Decimal(precision: 4, doubleValue: -1111.9999),
      '-11.111,9999': Decimal(precision: 4, doubleValue: -11111.9999),
      '-11111,9999': Decimal(precision: 4, doubleValue: -11111.9999),
      '-111.111,9999': Decimal(precision: 4, doubleValue: -111111.9999),
      '-111111,9999': Decimal(precision: 4, doubleValue: -111111.9999),
      '-1.111.111,9999': Decimal(precision: 4, doubleValue: -1111111.9999),
      '-1111111,9999': Decimal(precision: 4, doubleValue: -1111111.9999),
      '-11.111.111,9999': Decimal(precision: 4, doubleValue: -11111111.9999),
      '-11111111,9999': Decimal(precision: 4, doubleValue: -11111111.9999),
      '-111.111.111,9999': Decimal(precision: 4, doubleValue: -111111111.9999),
      '-111111111,9999': Decimal(precision: 4, doubleValue: -111111111.9999),
      '-1.111.111.111,9999': Decimal(
        precision: 4,
        doubleValue: -1111111111.9999,
      ),
      '-1111111111,9999': Decimal(precision: 4, doubleValue: -1111111111.9999),
      '-11.111.111.111,9999': Decimal(
        precision: 4,
        doubleValue: -11111111111.9999,
      ),
      '-11111111111,9999': Decimal(
        precision: 4,
        doubleValue: -11111111111.9999,
      ),
      '-111.111.111.111,9999': Decimal(
        precision: 4,
        doubleValue: -111111111111.9999,
      ),
      '-111111111111,9999': Decimal(
        precision: 4,
        doubleValue: -111111111111.9999,
      ),
    };

    DecimalValidator validator = DecimalValidator(4);

    for (final MapEntry<String?, Decimal?> input in parseTests.entries) {
      test(
        'Testing: ${input.key}',
        () => expect(validator.parse(input.key), input.value),
      );
    }
  });

  group('DecimalValidator format', () {
    Map<Decimal, String> formatTest = <Decimal, String>{
      /// Zero
      Decimal(precision: 4, doubleValue: 0): '0,0000',
      Decimal(precision: 4, doubleValue: 0.00001): '0,0000',
      Decimal(precision: 4, doubleValue: 0.00004): '0,0000',
      Decimal(precision: 4, doubleValue: -0.00001): '0,0000',
      Decimal(precision: 4, doubleValue: -0.00004): '0,0000',

      /// Positive
      Decimal(precision: 4, doubleValue: 0.1): '0,1000',
      Decimal(precision: 4, doubleValue: 0.01): '0,0100',
      Decimal(precision: 4, doubleValue: 0.001): '0,0010',
      Decimal(precision: 4, doubleValue: 0.0001): '0,0001',
      Decimal(precision: 4, doubleValue: 0.00005): '0,0001',
      Decimal(precision: 4, doubleValue: 0.00009): '0,0001',
      Decimal(precision: 4, doubleValue: 1): '1,0000',
      Decimal(precision: 4, doubleValue: 1.1): '1,1000',
      Decimal(precision: 4, doubleValue: 1.11): '1,1100',
      Decimal(precision: 4, doubleValue: 1.111): '1,1110',
      Decimal(precision: 4, doubleValue: 1.1111): '1,1111',
      Decimal(precision: 4, doubleValue: 1.11111): '1,1111',
      Decimal(precision: 4, doubleValue: 1.11114): '1,1111',
      Decimal(precision: 4, doubleValue: 1.11115): '1,1112',
      Decimal(precision: 4, doubleValue: 1.11119): '1,1112',
      Decimal(precision: 4, doubleValue: 1.01): '1,0100',
      Decimal(precision: 4, doubleValue: 1.001): '1,0010',
      Decimal(precision: 4, doubleValue: 1.0001): '1,0001',
      Decimal(precision: 4, doubleValue: 1.00011): '1,0001',
      Decimal(precision: 4, doubleValue: 1.00014): '1,0001',
      Decimal(precision: 4, doubleValue: 1.00015): '1,0002',
      Decimal(precision: 4, doubleValue: 1.00019): '1,0002',
      Decimal(precision: 4, doubleValue: 1.9999): '1,9999',
      Decimal(precision: 4, doubleValue: 11.9999): '11,9999',
      Decimal(precision: 4, doubleValue: 111.9999): '111,9999',
      Decimal(precision: 4, doubleValue: 1111.9999): '1.111,9999',
      Decimal(precision: 4, doubleValue: 11111.9999): '11.111,9999',
      Decimal(precision: 4, doubleValue: 111111.9999): '111.111,9999',
      Decimal(precision: 4, doubleValue: 1111111.9999): '1.111.111,9999',
      Decimal(precision: 4, doubleValue: 11111111.9999): '11.111.111,9999',
      Decimal(precision: 4, doubleValue: 111111111.9999): '111.111.111,9999',
      Decimal(precision: 4, doubleValue: 1111111111.9999): '1.111.111.111,9999',
      Decimal(precision: 4, doubleValue: 11111111111.9999):
          '11.111.111.111,9999',
      Decimal(precision: 4, doubleValue: 111111111111.9999):
          '111.111.111.111,9999',

      /// Negative
      Decimal(precision: 4, doubleValue: -0.1): '-0,1000',
      Decimal(precision: 4, doubleValue: -0.01): '-0,0100',
      Decimal(precision: 4, doubleValue: -0.001): '-0,0010',
      Decimal(precision: 4, doubleValue: -0.0001): '-0,0001',
      Decimal(precision: 4, doubleValue: -0.00005): '-0,0001',
      Decimal(precision: 4, doubleValue: -0.00009): '-0,0001',
      Decimal(precision: 4, doubleValue: -1): '-1,0000',
      Decimal(precision: 4, doubleValue: -1.1): '-1,1000',
      Decimal(precision: 4, doubleValue: -1.11): '-1,1100',
      Decimal(precision: 4, doubleValue: -1.111): '-1,1110',
      Decimal(precision: 4, doubleValue: -1.1111): '-1,1111',
      Decimal(precision: 4, doubleValue: -1.11111): '-1,1111',
      Decimal(precision: 4, doubleValue: -1.11114): '-1,1111',
      Decimal(precision: 4, doubleValue: -1.11115): '-1,1112',
      Decimal(precision: 4, doubleValue: -1.11119): '-1,1112',
      Decimal(precision: 4, doubleValue: -1.01): '-1,0100',
      Decimal(precision: 4, doubleValue: -1.001): '-1,0010',
      Decimal(precision: 4, doubleValue: -1.0001): '-1,0001',
      Decimal(precision: 4, doubleValue: -1.00011): '-1,0001',
      Decimal(precision: 4, doubleValue: -1.00014): '-1,0001',
      Decimal(precision: 4, doubleValue: -1.00015): '-1,0002',
      Decimal(precision: 4, doubleValue: -1.00019): '-1,0002',
      Decimal(precision: 4, doubleValue: -1.9999): '-1,9999',
      Decimal(precision: 4, doubleValue: -11.9999): '-11,9999',
      Decimal(precision: 4, doubleValue: -111.9999): '-111,9999',
      Decimal(precision: 4, doubleValue: -1111.9999): '-1.111,9999',
      Decimal(precision: 4, doubleValue: -11111.9999): '-11.111,9999',
      Decimal(precision: 4, doubleValue: -111111.9999): '-111.111,9999',
      Decimal(precision: 4, doubleValue: -1111111.9999): '-1.111.111,9999',
      Decimal(precision: 4, doubleValue: -11111111.9999): '-11.111.111,9999',
      Decimal(precision: 4, doubleValue: -111111111.9999): '-111.111.111,9999',
      Decimal(precision: 4, doubleValue: -1111111111.9999):
          '-1.111.111.111,9999',
      Decimal(precision: 4, doubleValue: -11111111111.9999):
          '-11.111.111.111,9999',
      Decimal(precision: 4, doubleValue: -111111111111.9999):
          '-111.111.111.111,9999',
    };

    DecimalValidator validator = DecimalValidator(4);

    for (final MapEntry<Decimal, String> input in formatTest.entries) {
      test(
        'Testing: ${input.key} => ${input.value}',
        () => expect(validator.format(input.key), input.value),
      );
    }
  });

  group('NewDecimalValidator Coverage', () {
    DecimalValidator validator = DecimalValidator(4);
    test('keyboard', () => expect(validator.keyboard, isNotNull));
  });
}

void _formatWithOtherPrecision() {
  group('DecimalValidator format with another precision', () {
    final Map<Decimal, String> tests = <Decimal, String>{
      Decimal(precision: 2, bigIntValue: BigInt.from(12345)): '123,4500',
      Decimal(precision: 3, bigIntValue: BigInt.from(1500)): '1,5000',
      Decimal(precision: 6, bigIntValue: BigInt.from(1234567)): '1,2346',
      Decimal(precision: 6, bigIntValue: BigInt.from(-1234549)): '-1,2345',
      Decimal(precision: 0, bigIntValue: BigInt.from(12345)): '12.345,0000',
    };

    final DecimalValidator validator = DecimalValidator(4);

    for (final MapEntry<Decimal, String> input in tests.entries) {
      test('Testing: ${input.key} (precision ${input.key.precision})', () {
        expect(validator.format(input.key), input.value);
      });
    }

    test('Precision 0 validator rounds to an integer', () {
      expect(
        DecimalValidator(0)
            .format(Decimal(precision: 2, bigIntValue: BigInt.from(123450))),
        '1.235',
      );
    });
  });
}
