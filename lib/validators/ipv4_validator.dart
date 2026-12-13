import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/ipv4_address.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class Ipv4Validator extends AbstractValidator<String> {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    '#': RegExp('[0-9.]'),
  };

  Ipv4Validator()
    : super(<TextInputFormatter>[
        MaskTextInputFormatter(mask: '###############', filter: _filter),
      ]);

  @override
  TextInputType get keyboard => TextInputType.number;

  @override
  String? format(String? value) => value;

  @override
  String? strip(String? value) => value;

  @override
  bool isValid(String? value) =>
      value?.let((String it) => isNull(valid(it))) ?? false;

  @override
  String? parse(String? value) =>
      Ipv4Address.tryParse(value) == null ? null : value;

  @override
  String? valid(String? value) =>
      parse(value) == null ? FollyMessages.current.ipv4Invalid : null;
}
