import 'package:flutter/services.dart';
import 'package:folly_fields/controllers/integer_editing_controller.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:material_ui/material_ui.dart';

class IntegerField extends StringField {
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
    super.onChanged,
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
         validator: (String? value) =>
             enabled ? validator?.call(int.tryParse(value ?? '')) : null,
         minLines: 1,
         maxLines: 1,
         obscureText: false,
         inputFormatter: <TextInputFormatter>[
           FilteringTextInputFormatter.allow(RegExp('^-?[0-9]*')),
         ],
         onSaved: (String? value) {
           if (enabled) onSaved?.call(int.tryParse(value ?? ''));
         },
         initialValue: initialValue?.toString(),
         autocorrect: false,
         enableSuggestions: false,
         textCapitalization: TextCapitalization.none,
       );
}
