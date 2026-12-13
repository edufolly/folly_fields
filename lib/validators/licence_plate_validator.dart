import 'package:flutter/services.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class LicencePlateValidator extends AbstractStringValidator {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    'A': RegExp('[a-zA-Z]'),
    '9': RegExp('[0-9]'),
    '#': RegExp('[a-zA-Z0-9]'),
  };
  static final RegExp _format = RegExp(
    r'^([A-Z]{3})([0-9])([A-Z0-9])([0-9]{2})$',
  );
  static final RegExp _invalidChars = RegExp('[^A-Z0-9]');

  LicencePlateValidator()
    : super(<TextInputFormatter>[
        UppercaseMask(mask: 'AAA-9#99', filter: _filter),
      ]);

  @override
  String? format(String? value) => strip(value)
      ?.replaceAllMapped(_format, (Match m) => '${m[1]}-${m[2]}${m[3]}${m[4]}');

  @override
  String? strip(String? value) => value?.replaceAll(_invalidChars, '');

  @override
  String invalidMessage(FollyMessages messages) =>
      messages.licencePlateRequired;

  @override
  bool isValid(String? value) {
    String? v = strip(value);

    if (v == null || v.length != 7) return false;

    return format(v)?.length == 8;
  }
}
