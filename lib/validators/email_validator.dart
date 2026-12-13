import 'package:email_validator/email_validator.dart' as ev;
import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:material_ui/material_ui.dart';

class EmailValidator extends AbstractStringValidator {
  EmailValidator() : super();

  @override
  TextInputType get keyboard => TextInputType.emailAddress;

  @override
  String? format(String? value) => value;

  @override
  String? strip(String? value) => value;

  @override
  String invalidMessage(FollyMessages messages) => messages.emailRequired;

  @override
  bool isValid(String? value) =>
      value?.let(ev.EmailValidator.validate) ?? false;
}
