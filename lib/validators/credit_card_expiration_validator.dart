import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/date_time_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class CreditCardExpirationValidator extends AbstractStringValidator {
  static final RegExp _nonDigits = RegExp(r'\D');

  CreditCardExpirationValidator()
    : super(<TextInputFormatter>[MaskTextInputFormatter(mask: '##/##')]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? format(String? value) => value;

  @override
  String? strip(String? value) => value;

  @override
  String invalidMessage(FollyMessages messages) =>
      messages.creditCardExpirationRequired;

  @override
  bool isValid(String? value) {
    String? v = value?.replaceAll(_nonDigits, '');

    if (v == null || v.length != 4) return false;

    int? monthNum = int.tryParse(v.substring(0, 2));

    if (monthNum == null || monthNum < 1 || monthNum > 12) return false;

    int? yearNum = int.tryParse(v.substring(2));

    if (yearNum == null) return false;

    yearNum += 2000;

    // A card is valid until the end of its expiration month.
    return !DateTime(yearNum, monthNum).isBefore(DateTime.now().monthFirstDay);
  }
}
