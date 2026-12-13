import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/folly_utils.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class ColorValidator extends AbstractValidator<Color> {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    'A': RegExp('[0-9A-Fa-f]'),
  };

  ColorValidator()
    : super(<TextInputFormatter>[
        MaskTextInputFormatter(mask: 'AAAAAAAA', filter: _filter),
      ]);

  @override
  String? format(Color? value) => value?.let(FollyUtils.colorHex);

  @override
  String? strip(String? value) => value;

  @override
  bool isValid(String? value) => valid(value) == null;

  @override
  Color? parse(String? text) => FollyUtils.colorParse(text);

  @override
  String? valid(String? value) =>
      parse(value) == null ? FollyMessages.current.colorInvalid : null;
}
