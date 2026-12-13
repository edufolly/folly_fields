import 'dart:math';

import 'package:flutter/services.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:folly_fields/util/credit_card_type.dart';
import 'package:folly_fields/util/folly_format.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

/// The security code (CVV) of a credit card.
///
/// [onSaved] and [onChanged] receive the code, or null when it is empty.
class CreditCardCodeField extends StringField {
  /// Replaces the message template of the built-in rule, including the message
  /// shown when the field is [required] and empty. `%1$s` is the label.
  final String? validatorMessage;

  /// Creates a field for the code of [creditCardType].
  ///
  /// [required] is checked first. A [validator] replaces the built-in rule
  /// for non-empty values.
  CreditCardCodeField({
    required CreditCardType creditCardType,
    this.validatorMessage,
    super.labelPrefix,
    String? label,
    super.controller,
    FormFieldValidator<String>? validator,
    super.textAlign,
    super.onSaved,
    super.initialValue,
    super.enabled,
    super.autoValidateMode,
    super.onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
    super.autocorrect = false,
    super.enableSuggestions = false,
    super.textCapitalization,
    super.scrollPadding,
    super.enableInteractiveSelection,
    super.required,
    super.style,
    super.decoration,
    super.padding,
    super.contentPadding,
    super.counterText,
    super.prefix,
    super.prefixIcon,
    super.suffix,
    super.suffixIcon,
    super.onTap,
    super.autofillHints,
    super.sizeExtraSmall,
    super.sizeSmall,
    super.sizeMedium,
    super.sizeLarge,
    super.sizeExtraLarge,
    super.minHeight,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'initialValue or controller must be null.',
       ),
       super(
         keyboard: TextInputType.number,
         label: label ?? creditCardType.code.name,
         validator:
             validator ??
             (String? value) => value != null && creditCardType.cvvCheck(value)
                 ? null
                 : _message(
                     validatorMessage,
                     label ?? creditCardType.code.name,
                   ),
         minLines: 1,
         maxLines: 1,
         maxLength: creditCardType.code.size.fold<int>(0, max),
         hintText: List<String>.generate(
           creditCardType.code.size.fold<int>(0, max),
           (_) => 'X',
         ).join(),
         obscureText: false,
         inputFormatter: <TextInputFormatter>[
           FilteringTextInputFormatter.digitsOnly,
         ],
       );

  @override
  String get requiredMessage => _message(validatorMessage, label);
}

String _message(String? validatorMessage, String? label) => follyFormat(
  validatorMessage ?? FollyMessages.current.creditCardCodeRequired,
  <Object?>[label],
);
