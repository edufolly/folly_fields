import 'package:folly_fields/fields/validator_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/mac_address_validator.dart';
import 'package:material_ui/material_ui.dart';

class MacAddressField extends ValidatorField {
  MacAddressField({
    MacAddressValidator? macAddressValidator,
    super.validatorMessage,
    super.labelPrefix,
    super.label,
    super.labelWidget,
    super.controller,
    super.validator,
    super.inputFormatter,
    super.textAlign,
    super.onSaved,
    super.initialValue,
    super.enabled,
    super.autoValidateMode,
    super.onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
    super.autocorrect,
    super.enableSuggestions = true,
    super.scrollPadding,
    super.enableInteractiveSelection,
    super.required,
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
         validatorMessageOf: (FollyMessages m) => m.macAddressRequired,
         abstractValidator: macAddressValidator ?? MacAddressValidator(),
         maxLength: 17,
         textCapitalization: TextCapitalization.characters,
       );
}
