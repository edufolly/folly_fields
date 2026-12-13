import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/string_extension.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:folly_fields/util/decimal_text_formatter.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class DecimalValidator extends AbstractValidator<Decimal> {
  final int precision;
  final String decimalSeparator;
  final String thousandSeparator;

  DecimalValidator(
    this.precision, {
    this.decimalSeparator = ',',
    this.thousandSeparator = '.',
  }) : assert(precision >= 0, 'precision must be equals or greater than zero.'),
       super(<TextInputFormatter>[
         DecimalTextFormatter(
           precision: precision,
           decimalSeparator: decimalSeparator,
           thousandSeparator: thousandSeparator,
         ),
       ]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? strip(String? value) => value;

  @override
  String? format(Decimal? decimal) {
    if (decimal == null) return null;

    final Decimal scaled = _rescale(decimal);

    List<String> parts = scaled
        .toString()
        .replaceAll('.', '')
        .replaceAll('-', '')
        .split('')
        .reversed
        .toList();

    int start = precision + 4;
    if (precision > 0) {
      parts.insert(precision, decimalSeparator);
    } else {
      start = 3;
    }

    for (int pos = start; parts.length > pos; pos += 4) {
      parts.insert(pos, thousandSeparator);
    }

    if (scaled.bigIntValue.isNegative) {
      parts.add('-');
    }

    return parts.reversed.join();
  }

  /// [decimal] with this validator's [precision], rounding half away from
  /// zero when it has more digits.
  Decimal _rescale(Decimal decimal) {
    final int diff = precision - decimal.precision;
    if (diff == 0) return decimal;

    final BigInt value = decimal.bigIntValue;

    if (diff > 0) {
      return Decimal(
        precision: precision,
        bigIntValue: value * BigInt.from(10).pow(diff),
      );
    }

    final BigInt divisor = BigInt.from(10).pow(-diff);
    final BigInt rounded = (value.abs() + divisor ~/ BigInt.two) ~/ divisor;

    return Decimal(
      precision: precision,
      bigIntValue: value.isNegative ? -rounded : rounded,
    );
  }

  @override
  Decimal? parse(String? value) {
    if (value.isNullOrBlank) return null;

    bool isNegative = value!.trim().startsWith('-');

    String newValue = value.replaceAll('-', '');

    int sepPos = newValue.indexOf(decimalSeparator);

    String integerPart = '0';
    String decimalPart = '0';

    if (sepPos < 0) {
      integerPart = super.strip(newValue)!;
    } else if (sepPos == 0) {
      decimalPart = super.strip(newValue)!;
    } else {
      integerPart = super.strip(newValue.substring(0, sepPos))!;
      decimalPart = super.strip(newValue.substring(sepPos))!;
    }

    if (decimalPart.length > precision) {
      decimalPart = decimalPart.substring(0, precision);
    }

    final String digits =
        (integerPart.isEmpty ? '0' : integerPart) +
        decimalPart.padRight(precision, '0').substring(0, precision);

    final BigInt scaled = BigInt.parse(digits);

    return Decimal(
      precision: precision,
      bigIntValue: isNegative ? -scaled : scaled,
    );
  }

  @override
  String? valid(String? value) =>
      value == null || value.trim().isEmpty || parse(value) != null
      ? null
      : FollyMessages.current.decimalInvalid;
}
