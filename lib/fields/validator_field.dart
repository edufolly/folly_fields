import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/extensions/string_extension.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:material_ui/material_ui.dart';

class ValidatorField extends StringField {
  ValidatorField({
    required AbstractValidator<String> abstractValidator,
    String? validatorMessage,
    FollyMessageGetter validatorMessageOf = _valueInvalid,
    bool required = true,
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
    super.onChanged,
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
         validator: enabled
             ? (String? value) {
                 if (!required && isNullOrBlank(value)) return null;

                 if (validator != null) return validator(value);

                 if (!abstractValidator.isValid(value)) {
                   return validatorMessage ??
                       validatorMessageOf(FollyMessages.current);
                 }

                 return null;
               }
             : null,
         minLines: 1,
         maxLines: 1,
         inputFormatter: <TextInputFormatter>[
           ...abstractValidator.inputFormatters ?? <TextInputFormatter>[],
           ...inputFormatter ?? <TextInputFormatter>[],
         ],
         onSaved: enabled
             ? (String? value) =>
                   onSaved?.call(value?.let(abstractValidator.strip))
             : null,
         initialValue: initialValue != null
             ? abstractValidator.format(initialValue)
             : null,
       );
}

String _valueInvalid(FollyMessages messages) => messages.valueInvalid;
