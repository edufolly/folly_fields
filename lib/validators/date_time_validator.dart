import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/folly_utils.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:intl/intl.dart';

/// Validates, parses and formats a date and time with [dateFormat].
///
/// When [locale] is null, it uses the current intl locale
/// ([Intl.getCurrentLocale]) at the time the text is parsed or formatted.
class DateTimeValidator extends AbstractValidator<DateTime> {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    'A': RegExp('[0-2]'),
    'B': RegExp('[0-3]'),
    'C': RegExp('[0-5]'),
    'D': RegExp('[0-1]'),
    '#': RegExp('[0-9]'),
  };

  static const String defaultDateFormat = 'dd/MM/yyyy HH:mm';
  static const String defaultMask = 'B#/D#/#### A#:C#';

  final String? locale;
  final String dateFormat;

  DateFormat? _formatter;
  String? _formatterLocale;

  DateTimeValidator({
    this.locale,
    this.dateFormat = defaultDateFormat,
    String mask = defaultMask,
  }) : super(<TextInputFormatter>[
         MaskTextInputFormatter(mask: mask, filter: _filter),
       ]);

  /// The [DateFormat] for [dateFormat] and the resolved locale, built once
  /// per locale.
  DateFormat get _dateFormat {
    String current = locale ?? Intl.getCurrentLocale();
    DateFormat? cached = _formatter;
    if (cached != null && _formatterLocale == current) return cached;
    _formatterLocale = current;
    return _formatter = DateFormat(dateFormat, current);
  }

  @override
  TextInputType get keyboard => TextInputType.datetime;

  @override
  String? format(DateTime? value) => value?.let(_dateFormat.format);

  @override
  String? strip(String? value) => value;

  /// Parses [text] strictly with [dateFormat]: the text must be exactly the
  /// formatted date (same widths, values in range), or the result is null.
  @override
  DateTime? parse(String? text) {
    String? value = text?.trim();

    if (value == null || value.isEmpty) return null;

    DateFormat formatter = _dateFormat;

    try {
      DateTime date = formatter.parseStrict(value);

      return formatter.format(date).toLowerCase() == value.toLowerCase()
          ? date
          : null;
    } on FormatException catch (_) {
      return null;
    }
  }

  @override
  String? valid(String? value) {
    if (value == null || value.trim().isEmpty) {
      return FollyMessages.current.dateTimeInvalid;
    }

    if (parse(value) != null) return null;

    if (dateFormat == defaultDateFormat) {
      List<String> parts = value.trim().split(' ');

      if (parts.length != 2) return FollyMessages.current.dateTimePartsInvalid;

      return FollyUtils.validDate(parts.first) ??
          FollyUtils.validTime(parts.last) ??
          FollyMessages.current.dateTimeInvalid;
    }

    return FollyMessages.current.dateTimeInvalid;
  }
}
