import 'package:cpf_cnpj_validator/cnpj_validator.dart';
import 'package:cpf_cnpj_validator/cpf_validator.dart';
import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class CpfCnpjValidator extends AbstractStringValidator {
  CpfCnpjValidator()
    : super(<TextInputFormatter>[
        ChangeMask(
          firstMask: '###.###.###-##',
          secondMask: '##.###.###/####-##',
        ),
      ]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? format(String? value) => strip(value)?.let(
    (String it) =>
        it.length > 11 ? CNPJValidator.format(it) : CPFValidator.format(it),
  );

  @override
  String invalidMessage(FollyMessages messages) => messages.cpfCnpjRequired;

  @override
  bool isValid(String? value) =>
      strip(value)
          .takeUnless(isNull)
          ?.let(
            (String it) => it.length > 11
                ? CNPJValidator.isValid(it, false)
                : CPFValidator.isValid(it, false),
          ) ??
      false;
}
