import 'package:flutter/services.dart';
import 'package:folly_fields/controllers/integer_editing_controller.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:folly_fields/src/int_parser.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

/// A field for an integer.
///
/// [onSaved] and [onChanged] receive the parsed value, or null when the text
/// is empty or not a number.
class IntegerField extends StringField {
  /// Creates an integer field.
  ///
  /// [required] is checked first (on the text). [validator] receives the
  /// parsed value of a non-empty text.
  IntegerField({
    super.labelPrefix,
    super.label,
    super.labelWidget,
    IntegerEditingController? controller,
    FormFieldValidator<int?>? validator,
    super.textAlign = TextAlign.end,
    super.maxLength,
    FormFieldSetter<int?>? onSaved,
    int? initialValue,
    super.enabled,
    super.autoValidateMode,
    ValueChanged<int?>? onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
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
    super.required,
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
         controller: controller,
         keyboard: TextInputType.number,
         validator: (String? value) {
           final int? number = _parse(value);

           // Text such as '-' or a number out of range is not empty, but is
           // not an integer either.
           if (number == null) return FollyMessages.current.integerInvalid;

           return validator?.call(number);
         },
         minLines: 1,
         maxLines: 1,
         obscureText: false,
         inputFormatter: <TextInputFormatter>[
           FilteringTextInputFormatter.allow(RegExp('^-?[0-9]*')),
         ],
         onSaved: onSaved == null
             ? null
             : (String? value) => onSaved(_parse(value)),
         onChanged: onChanged == null
             ? null
             : (String? value) => onChanged(_parse(value)),
         initialValue: initialValue?.toString(),
         autocorrect: false,
         enableSuggestions: false,
         textCapitalization: TextCapitalization.none,
       );
}

int? _parse(String? value) => value == null ? null : tryParseInt(value);
