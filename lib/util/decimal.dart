import 'package:flutter/foundation.dart';
import 'package:folly_fields/extensions/scope_extension.dart';

/// A decimal number with a fixed [precision] (digits after the point).
///
/// The value is kept as a [BigInt] scaled by 10^[precision] (123.45 with
/// precision 2 is kept as 12345), so it is exact on every platform, web
/// included, and for any size. [doubleValue] is an approximation of it.
@immutable
class Decimal {
  static final BigInt _ten = BigInt.from(10);

  /// Digits after the decimal point.
  final int precision;

  final BigInt _value;

  /// Creates a decimal from at most one of [intValue], [bigIntValue] (both
  /// scaled by 10^[precision]: 12345 with precision 2 is 123.45) or
  /// [doubleValue] (rounded to [precision]). None of them means zero.
  Decimal({
    required this.precision,
    int? intValue,
    double? doubleValue,
    BigInt? bigIntValue,
  }) : assert(precision >= 0, 'precision must be positive or zero'),
       assert(
         <Object?>[intValue, doubleValue, bigIntValue].nonNulls.length <= 1,
         'only one of intValue, doubleValue and bigIntValue can be set',
       ),
       _value =
           bigIntValue ??
           intValue?.let(BigInt.from) ??
           doubleValue?.let((double it) => _fromDouble(it, precision)) ??
           BigInt.zero;

  /// The value scaled by 10^[precision], exact for any size.
  BigInt get bigIntValue => _value;

  /// The value scaled by 10^[precision].
  ///
  /// Throws a [RangeError] when it does not fit an [int]; use [bigIntValue]
  /// for those values.
  int get intValue {
    if (!_value.isValidInt) {
      throw RangeError('$this does not fit an int; use bigIntValue.');
    }

    return _value.toInt();
  }

  /// The value as a double, which may not be exact.
  double get doubleValue => double.parse(toString());

  /// The value with exactly [precision] digits after the point, such as
  /// '-0.05'.
  @override
  String toString() {
    final String digits = _value.abs().toString().padLeft(precision + 1, '0');
    final String sign = _value.isNegative ? '-' : '';

    if (precision == 0) return '$sign$digits';

    final int point = digits.length - precision;

    return '$sign${digits.substring(0, point)}.${digits.substring(point)}';
  }

  @override
  int get hashCode => Object.hash(precision, _value);

  @override
  bool operator ==(Object other) =>
      other is Decimal &&
      precision == other.precision &&
      _value == other._value;

  static BigInt _fromDouble(double value, int precision) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'doubleValue', 'must be finite');
    }

    // toStringAsFixed rounds exactly but switches to exponent notation from
    // 1e21 on; such values have no fraction left to round.
    if (value.abs() >= 1e21) {
      return BigInt.from(value) * _ten.pow(precision);
    }

    return BigInt.parse(value.toStringAsFixed(precision).replaceAll('.', ''));
  }
}
