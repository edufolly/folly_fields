import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/extensions/num_extension.dart';

void main() {
  group('NumExtension min', () {
    Set<(num, num, num)> domain = <(num, num, num)>{
      (3, 5, 3),
      (5, 3, 3),
      (3, 5.5, 3),
      (5.5, 3, 3),
      (3.5, 5, 3.5),
      (5, 3.5, 3.5),
      (-1, 0.5, -1),
      (2, 2, 2),
    };

    for (final (num a, num b, num expected) in domain) {
      test('$a.min($b) => $expected', () => expect(a.min(b), expected));
    }

    test('mixed types do not throw', () {
      double value = 3.min(5.5).toDouble();
      expect(value, 3.0);
    });
  });

  group('NumExtension max', () {
    Set<(num, num, num)> domain = <(num, num, num)>{
      (3, 5, 5),
      (5, 3, 5),
      (3, 5.5, 5.5),
      (5.5, 3, 5.5),
      (3.5, 5, 5),
      (5, 3.5, 5),
      (-1, 0.5, 0.5),
      (2, 2, 2),
    };

    for (final (num a, num b, num expected) in domain) {
      test('$a.max($b) => $expected', () => expect(a.max(b), expected));
    }

    test('mixed types do not throw', () {
      int value = 3.max(5.5).toInt();
      expect(value, 5);
    });
  });
}
