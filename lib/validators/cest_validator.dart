import 'package:flutter/services.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class CestValidator extends AbstractStringValidator {
  static final RegExp _format = RegExp(r'^(\d{2})(\d{3})(\d{2})$');

  CestValidator()
    : super(<TextInputFormatter>[MaskTextInputFormatter(mask: '##.###.##')]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? format(String? value) =>
      strip(value)
          ?.replaceAllMapped(_format, (Match m) => '${m[1]}.${m[2]}.${m[3]}');

  @override
  String invalidMessage(FollyMessages messages) => messages.cestRequired;

  @override
  bool isValid(String? value) => strip(value)?.length == 7;
}
