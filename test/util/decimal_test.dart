import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:folly_fields/util/folly_validators.dart';
import 'package:folly_fields/validators/decimal_validator.dart';

/// Edge values of every decimal place up to [max]: 0, 1, 9, 10, 11, 99, ...
List<int> _edges(int max) {
  final Set<int> values = <int>{0, 1, max};
  for (int power = 10; power <= max; power *= 10) {
    values.addAll(<int>[power - 1, power, power + 1]);
  }
  return values.where((int value) => value <= max).toList()..sort();
}

/// A fixed sample of [count] values between 0 and [max], always the same.
List<int> _sample(int max, {int count = 2000, int seed = 42}) {
  final Random random = Random(seed);
  return List<int>.generate(count, (_) => random.nextInt(max + 1));
}

void main() {
  const int max = 9999999;

  group('Decimal intValue round trip', () {
    for (int precision = 0; precision <= 4; precision++) {
      final List<int> values = <int>[..._edges(max), ..._sample(max)];

      test('precision $precision (${values.length} values)', () {
        for (final int value in values) {
          expect(
            Decimal(precision: precision, intValue: value).intValue,
            value,
            reason: 'intValue $value',
          );
          expect(
            Decimal(precision: precision, intValue: -value).intValue,
            -value,
            reason: 'intValue -$value',
          );
        }
      });
    }
  });

  group('Decimal values', () {
    test('doubleValue moves the decimal point by the precision', () {
      expect(Decimal(precision: 2, intValue: 12345).doubleValue, 123.45);
      expect(Decimal(precision: 0, intValue: 12345).doubleValue, 12345);
      expect(Decimal(precision: 4, intValue: 12345).doubleValue, 1.2345);
    });

    test('doubleValue is rounded to the precision', () {
      expect(Decimal(precision: 2, doubleValue: 1.239).doubleValue, 1.24);
      expect(Decimal(precision: 0, doubleValue: 1.6).doubleValue, 2);
      expect(Decimal(precision: 2, doubleValue: 1.239).intValue, 124);
    });

    test('toString shows exactly precision decimal places', () {
      expect(Decimal(precision: 2, intValue: 12345).toString(), '123.45');
      expect(Decimal(precision: 2, intValue: 5).toString(), '0.05');
      expect(Decimal(precision: 3, intValue: 0).toString(), '0.000');
      expect(Decimal(precision: 0, intValue: 7).toString(), '7');
      expect(Decimal(precision: 2, intValue: -5).toString(), '-0.05');
    });

    test('no value means zero', () {
      expect(Decimal(precision: 2).intValue, 0);
      expect(Decimal(precision: 2).doubleValue, 0);
    });

    test('equality uses precision and value', () {
      expect(
        Decimal(precision: 2, intValue: 100),
        Decimal(precision: 2, doubleValue: 1),
      );
      expect(
        Decimal(precision: 2, intValue: 100) ==
            Decimal(precision: 3, intValue: 1000),
        isFalse,
      );
      expect(
        Decimal(precision: 2, intValue: 100).hashCode,
        Decimal(precision: 2, doubleValue: 1).hashCode,
      );
    });
  });

  group('Decimal with BigInt (B22)', () {
    test('keeps exact values that a double cannot', () {
      expect(
        Decimal(precision: 2, bigIntValue: BigInt.from(30)).toString(),
        '0.30',
      );
      expect(
        Decimal(precision: 2, intValue: 10).bigIntValue +
            Decimal(precision: 2, intValue: 20).bigIntValue,
        BigInt.from(30),
      );
      // 1.005 is 1.00499999... as a double, so it rounds down, as before.
      expect(Decimal(precision: 2, doubleValue: 1.005).intValue, 100);
    });

    test('keeps values beyond the int and double ranges', () {
      final BigInt huge = BigInt.parse('123456789012345678901234567890');
      final Decimal decimal = Decimal(precision: 2, bigIntValue: huge);

      expect(decimal.bigIntValue, huge);
      expect(decimal.toString(), '1234567890123456789012345678.90');
      expect(() => decimal.intValue, throwsRangeError);
      expect(decimal.doubleValue, closeTo(1.2345678901234568e27, 1e12));
    });

    test('accepts large doubles without exponent notation', () {
      expect(
        Decimal(precision: 2, doubleValue: 1e22).bigIntValue,
        BigInt.from(10).pow(24),
      );
    });

    test('rejects non-finite doubles', () {
      expect(
        () => Decimal(precision: 2, doubleValue: double.nan),
        throwsArgumentError,
      );
      expect(
        () => Decimal(precision: 2, doubleValue: double.infinity),
        throwsArgumentError,
      );
    });

    test('bigIntValue equals intValue when it fits', () {
      final Decimal decimal = Decimal(precision: 3, intValue: -12345);

      expect(decimal.bigIntValue, BigInt.from(-12345));
      expect(decimal, Decimal(precision: 3, bigIntValue: BigInt.from(-12345)));
      expect(decimal.toString(), '-12.345');
    });

    test('DecimalValidator round-trips large values exactly', () {
      final DecimalValidator validator = DecimalValidator(2);
      const String text = '123.456.789.012.345.678.901,23';

      final Decimal? decimal = validator.parse(text);

      expect(decimal!.bigIntValue, BigInt.parse('12345678901234567890123'));
      expect(validator.format(decimal), text);
      expect(validator.format(validator.parse('-0,05')), '-0,05');
      expect(validator.parse('1,5')!.bigIntValue, BigInt.from(150));
      expect(validator.parse('1,999')!.bigIntValue, BigInt.from(199));
    });

    test('FollyValidators compare signs exactly', () {
      final Decimal tiny = Decimal(precision: 10, intValue: 1);
      final Decimal zero = Decimal(precision: 10);

      expect(FollyValidators.decimalGTZero(tiny), isNull);
      expect(FollyValidators.decimalGTZero(zero), isNotNull);
      expect(FollyValidators.decimalGTEZero(zero), isNull);
      expect(FollyValidators.decimalLTZero(zero), isNotNull);
      expect(FollyValidators.decimalLTEZero(zero), isNull);
    });
  });
}
