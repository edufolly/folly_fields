import 'dart:math';

extension NumExtension on num {
  num get toRadians => this * pi / 180;

  num get toDegrees => this * 180 / pi;

  double get log10 => (this == 0) ? 0 : log(this) / ln10;

  double logBase(num base) => (this == 0) ? 0 : log(this) / log(base);

  /// The smaller of this and [other]. Like `dart:math` `min`, the result is a
  /// [num]: `3.min(5.5)` is the [int] 3.
  num min(num other) => this < other ? this : other;

  /// The larger of this and [other]. Like `dart:math` `max`, the result is a
  /// [num]: `3.max(5.5)` is the [double] 5.5.
  num max(num other) => this > other ? this : other;
}
