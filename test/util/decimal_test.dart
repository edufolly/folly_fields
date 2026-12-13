import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/decimal.dart';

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
}
