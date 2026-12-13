import 'package:flutter/services.dart';
import 'package:folly_fields/util/folly_messages.dart';

/// Converts, formats and validates the text of a field.
///
/// [valid] returns the error message, from [FollyMessages], or null when the
/// text is valid. A field may show its own message instead.
abstract class AbstractValidator<T> {
  static final RegExp _nonDigits = RegExp(r'\D');

  final List<TextInputFormatter>? inputFormatters;

  AbstractValidator([this.inputFormatters]);

  TextInputType get keyboard => TextInputType.text;

  /// The text shown for [value].
  String? format(T? value);

  /// The text without its mask. By default, only the digits.
  String? strip(String? value) => value?.replaceAll(_nonDigits, '');

  /// The value of [value], or null when it is empty or invalid.
  T? parse(String? value);

  /// The error message for [value], or null when it is valid.
  String? valid(String? value);

  bool isValid(String? value) => valid(value) == null;
}

/// A validator whose value is the text itself, such as CPF or CEP.
///
/// Subclasses implement [isValid] and [invalidMessage].
abstract class AbstractStringValidator extends AbstractValidator<String> {
  AbstractStringValidator([super.inputFormatters]);

  /// The message shown when the text is invalid.
  String invalidMessage(FollyMessages messages);

  @override
  bool isValid(String? value);

  @override
  String? valid(String? value) =>
      isValid(value) ? null : invalidMessage(FollyMessages.current);

  @override
  String? parse(String? value) => isValid(value) ? value : null;
}
