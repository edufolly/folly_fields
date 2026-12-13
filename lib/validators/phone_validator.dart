import 'package:flutter/services.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class PhoneValidator extends AbstractStringValidator {
  static final RegExp _format = RegExp(r'^(\d{2})(\d{4,5})(\d{4})$');

  PhoneValidator()
    : super(<TextInputFormatter>[
        ChangeMask(firstMask: '(##) ####-####', secondMask: '(##) #####-####'),
      ]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? format(String? value) =>
      strip(value)
          ?.replaceAllMapped(_format, (Match m) => '(${m[1]}) ${m[2]}-${m[3]}');

  @override
  String invalidMessage(FollyMessages messages) => messages.phoneRequired;

  @override
  bool isValid(String? value) {
    String? v = strip(value);

    /// phone must have 10 or 11 chars
    if (v == null || v.length < 10 || v.length > 11) return false;

    /// Não existe DDD com zero.
    if (v[0] == '0' || v[1] == '0') return false;

    /// Telefones celulares sempre iniciam com 9.
    return !(v.length == 11 && v[2] != '9');
  }
}
