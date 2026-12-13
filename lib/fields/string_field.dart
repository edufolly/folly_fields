import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/extensions/string_extension.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class StringField extends ResponsiveStateless {
  final String? labelPrefix;
  final String? label;
  final Widget? labelWidget;
  final TextEditingController? controller;
  final TextInputType keyboard;

  /// Validates a non-empty value (trimmed when [trimOnSaved] is true).
  ///
  /// It replaces the field's built-in rule, if the field has one. [required]
  /// is checked first, so this validator never sees an empty value. To add a
  /// rule on top of a built-in one, call it inside your validator, e.g.
  /// `CpfValidator().valid(value)`.
  final FormFieldValidator<String>? validator;
  final int minLines;
  final int maxLines;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatter;
  final TextAlign textAlign;
  final int? maxLength;

  /// Receives the value of the field: trimmed when [trimOnSaved] is true and
  /// null when empty if [emptyIsNull] is true. Not called when disabled.
  final FormFieldSetter<String>? onSaved;
  final String? initialValue;
  final bool enabled;
  final AutovalidateMode autoValidateMode;

  /// Called on every change with the same value [onSaved] would receive.
  final ValueChanged<String?>? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String?>? onFieldSubmitted;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final EdgeInsets scrollPadding;
  final bool enableInteractiveSelection;
  final bool readOnly;
  final TextStyle? style;
  final InputDecoration? decoration;
  final EdgeInsets padding;
  final String? hintText;
  final EdgeInsets? contentPadding;
  final String? counterText;
  final Widget? prefix;
  final Widget? prefixIcon;
  final Widget? suffix;
  final Widget? suffixIcon;
  final bool trimOnSaved;
  final bool emptyIsNull;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;

  /// Whether the field must not be empty or blank.
  ///
  /// Checked before [validator]: a required empty field shows
  /// [requiredMessage] and a non-required empty field is valid, whatever
  /// [validator] says.
  final bool required;

  const StringField({
    this.labelPrefix,
    this.label,
    this.labelWidget,
    this.controller,
    this.keyboard = TextInputType.text,
    this.validator,
    this.minLines = 1,
    this.maxLines = 1,
    this.obscureText = false,
    this.inputFormatter,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.onSaved,
    this.initialValue,
    this.enabled = true,
    this.autoValidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.scrollPadding = const EdgeInsets.all(20),
    this.enableInteractiveSelection = true,
    this.readOnly = false,
    this.style,
    this.decoration,
    this.padding = const EdgeInsets.all(8),
    this.hintText,
    this.contentPadding,
    this.counterText = '',
    this.prefix,
    this.prefixIcon,
    this.suffix,
    this.suffixIcon,
    this.trimOnSaved = true,
    this.emptyIsNull = true,
    this.onTap,
    this.autofillHints,
    this.required = true,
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
       );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    TextStyle? effectiveStyle = style ?? theme.textTheme.titleMedium;

    if (!enabled || readOnly) {
      effectiveStyle = effectiveStyle?.copyWith(color: theme.disabledColor);
    }

    InputDecoration effectiveDecoration = follyInputDecoration(
      context,
      decoration: decoration,
      labelPrefix: labelPrefix,
      label: label,
      labelWidget: labelWidget,
      prefix: prefix,
      prefixIcon: prefixIcon,
      suffix: suffix,
      suffixIcon: suffixIcon,
      counterText: counterText,
      enabled: enabled,
      hintText: hintText,
      contentPadding: contentPadding,
    );

    return Padding(
      padding: padding,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: effectiveDecoration,
        validator: enabled ? _internalValidator : null,
        minLines: minLines,
        maxLines: maxLines,
        obscureText: obscureText,
        inputFormatters: inputFormatter,
        textAlign: textAlign,
        maxLength: maxLength,
        onSaved: enabled && isNotNull(onSaved) ? _internalOnSave : null,
        initialValue: initialValue,
        enabled: enabled,
        autovalidateMode: autoValidateMode,
        onChanged: isNotNull(onChanged) ? _internalOnChanged : null,
        focusNode: focusNode,
        textInputAction: textInputAction,
        onFieldSubmitted: onFieldSubmitted,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        textCapitalization: textCapitalization,
        scrollPadding: scrollPadding,
        enableInteractiveSelection: enableInteractiveSelection,
        readOnly: readOnly,
        onTap: onTap,
        autofillHints: autofillHints,
        style: effectiveStyle,
      ),
    );
  }

  /// The message shown when the field is [required] and empty.
  @protected
  String get requiredMessage => FollyMessages.current.fieldRequired;

  String? _realValue(String value) {
    String result = trimOnSaved ? value.trim() : value;

    return emptyIsNull && result.isEmpty ? null : result;
  }

  String? _internalValidator(String? value) {
    if (isNullOrBlank(value)) return required ? requiredMessage : null;

    return validator?.call(value?.let(_realValue));
  }

  void _internalOnSave(String? value) => onSaved?.call(value?.let(_realValue));

  void _internalOnChanged(String value) => onChanged?.call(_realValue(value));
}
