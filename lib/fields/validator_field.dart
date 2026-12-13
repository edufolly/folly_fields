import 'package:flutter/services.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:material_ui/material_ui.dart';

/// A text field driven by an [AbstractValidator].
///
/// [onSaved] and [onChanged] receive the stripped value (the text without its
/// mask), or null when it is empty.
class ValidatorField extends StringField {
  /// The built-in rule, mask and keyboard of the field.
  final AbstractValidator<String> abstractValidator;

  /// Replaces the message of the built-in rule, including the message shown
  /// when the field is [required] and empty.
  final String? validatorMessage;

  /// Creates a field driven by [abstractValidator].
  ///
  /// [required] is checked first: an empty field shows [validatorMessage], or
  /// the message of the built-in rule, when required, and is valid otherwise.
  /// A [validator] replaces the built-in rule for non-empty values. To add a
  /// rule on top of the built-in one, call it inside your validator, e.g.
  /// `CpfValidator().valid(value)`.
  ValidatorField({
    required this.abstractValidator,
    this.validatorMessage,
    super.required,
    super.labelPrefix,
    super.label,
    super.labelWidget,
    super.controller,
    FormFieldValidator<String>? validator,
    super.obscureText,
    List<TextInputFormatter>? inputFormatter,
    super.textAlign,
    super.maxLength,
    FormFieldSetter<String>? onSaved,
    String? initialValue,
    super.enabled,
    super.autoValidateMode,
    ValueChanged<String?>? onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
    super.autocorrect = false,
    super.enableSuggestions = false,
    super.textCapitalization,
    super.scrollPadding,
    super.enableInteractiveSelection,
    super.readOnly,
    super.style,
    super.decoration,
    super.padding,
    super.hintText,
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
       assert(
         label == null || labelWidget == null,
         'label or labelWidget must be null.',
       ),
       super(
         keyboard: abstractValidator.keyboard,
         validator:
             validator ??
             (String? value) {
               String? message = abstractValidator.valid(value);

               return message == null ? null : validatorMessage ?? message;
             },
         minLines: 1,
         maxLines: 1,
         inputFormatter: <TextInputFormatter>[
           ...abstractValidator.inputFormatters ?? <TextInputFormatter>[],
           ...inputFormatter ?? <TextInputFormatter>[],
         ],
         onSaved: onSaved == null
             ? null
             : (String? value) => onSaved(_strip(abstractValidator, value)),
         onChanged: onChanged == null
             ? null
             : (String? value) => onChanged(_strip(abstractValidator, value)),
         initialValue: initialValue != null
             ? abstractValidator.format(initialValue)
             : null,
       );

  @override
  String get requiredMessage =>
      validatorMessage ??
      abstractValidator.valid('') ??
      FollyMessages.current.fieldRequired;
}

String? _strip(AbstractValidator<String> validator, String? value) {
  String? stripped = validator.strip(value);

  return stripped == null || stripped.isEmpty ? null : stripped;
}
