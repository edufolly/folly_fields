import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/extensions/string_extension.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class PasswordVisibleField extends ResponsiveStateful {
  final String? labelPrefix;
  final String? label;
  final Widget? labelWidget;
  final TextEditingController? controller;
  final TextInputType? keyboard;

  /// Validates a non-empty value. [required] is checked first, so this
  /// validator never sees an empty value.
  final String? Function(String? value)? validator;
  final List<TextInputFormatter>? inputFormatter;
  final TextAlign textAlign;
  final int? maxLength;

  /// Receives the password, or null when empty if [emptyIsNull] is true. Not
  /// called when disabled.
  final void Function(String? value)? onSaved;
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
  final bool filled;
  final Color? fillColor;
  final Iterable<String>? autofillHints;
  final TextStyle? style;
  final InputDecoration? decoration;
  final EdgeInsets padding;
  final bool startObscured;
  final String? hintText;
  final EdgeInsets? contentPadding;
  final String? counterText;
  final Widget? prefix;
  final Widget? prefixIcon;
  final bool emptyIsNull;
  final void Function()? onTap;

  /// Whether the field must not be empty or blank. Checked before
  /// [validator]; a non-required empty field is valid.
  final bool required;

  const PasswordVisibleField({
    this.labelPrefix,
    this.label,
    this.labelWidget,
    this.controller,
    this.keyboard,
    this.validator,
    this.inputFormatter,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.onSaved,
    this.enabled = true,
    this.autoValidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autocorrect = false,
    this.enableSuggestions = false,
    this.textCapitalization = TextCapitalization.none,
    this.scrollPadding = const EdgeInsets.all(20),
    this.enableInteractiveSelection = true,
    this.filled = false,
    this.fillColor,
    this.autofillHints,
    this.style,
    this.decoration,
    this.padding = const EdgeInsets.all(8),
    this.startObscured = true,
    this.hintText,
    this.contentPadding,
    this.counterText = '',
    this.prefix,
    this.prefixIcon,
    this.emptyIsNull = true,
    this.onTap,
    this.required = true,
    super.sizeExtraSmall,
    super.sizeSmall,
    super.sizeMedium,
    super.sizeLarge,
    super.sizeExtraLarge,
    super.minHeight,
    super.key,
  }) : assert(
         label == null || labelWidget == null,
         'label or labelWidget must be null.',
       );

  @override
  State<PasswordVisibleField> createState() => _PasswordToggleFieldState();
}

class _PasswordToggleFieldState extends State<PasswordVisibleField> {
  final ValueNotifier<bool?> obscuredNotifier = ValueNotifier<bool?>(null);

  @override
  void initState() {
    super.initState();
    obscuredNotifier.value = widget.startObscured;
  }

  @override
  Widget build(BuildContext context) {
    TextStyle effectiveStyle =
        widget.style ?? Theme.of(context).textTheme.titleMedium!;

    if (!widget.enabled) {
      effectiveStyle = effectiveStyle.copyWith(
        color: Theme.of(context).disabledColor,
      );
    }

    return ValueListenableBuilder<bool?>(
      valueListenable: obscuredNotifier,
      builder: (BuildContext context, bool? value, _) {
        InputDecoration effectiveDecoration = follyInputDecoration(
          context,
          decoration: widget.decoration,
          labelPrefix: widget.labelPrefix,
          label: widget.label,
          labelWidget: widget.labelWidget,
          prefix: widget.prefix,
          prefixIcon: widget.prefixIcon,
          counterText: widget.counterText,
          enabled: widget.enabled,
          filled: widget.filled,
          fillColor: widget.fillColor,
          hintText: widget.hintText,
          contentPadding: widget.contentPadding,
          suffixIcon: IconButton(
            icon: Icon(value ?? true ? Icons.visibility : Icons.visibility_off),
            onPressed: () =>
                obscuredNotifier.value = !(obscuredNotifier.value ?? true),
          ),
        );

        return Padding(
          padding: widget.padding,
          child: TextFormField(
            controller: widget.controller,
            keyboardType: widget.keyboard,
            decoration: effectiveDecoration,
            validator: widget.enabled ? _internalValidator : null,
            obscureText: value ?? true,
            inputFormatters: widget.inputFormatter,
            textAlign: widget.textAlign,
            maxLength: widget.maxLength,
            onSaved: widget.enabled && isNotNull(widget.onSaved)
                ? _internalOnSave
                : null,
            enabled: widget.enabled,
            autovalidateMode: widget.autoValidateMode,
            onChanged: isNotNull(widget.onChanged) ? _internalOnChanged : null,
            focusNode: widget.focusNode,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onFieldSubmitted,
            autocorrect: widget.autocorrect,
            enableSuggestions: widget.enableSuggestions,
            textCapitalization: widget.textCapitalization,
            scrollPadding: widget.scrollPadding,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            autofillHints: widget.autofillHints,
            onTap: widget.onTap,
            style: effectiveStyle,
          ),
        );
      },
    );
  }

  String? _realValue(String value) =>
      (widget.emptyIsNull && value.isEmpty) ? null : value;

  String? _internalValidator(String? value) {
    if (isNullOrBlank(value)) {
      return widget.required ? FollyMessages.current.fieldRequired : null;
    }

    return widget.validator?.call(value?.let(_realValue));
  }

  void _internalOnChanged(String value) =>
      widget.onChanged?.call(_realValue(value));

  void _internalOnSave(String? value) =>
      widget.onSaved?.call(value?.let(_realValue));

  @override
  void dispose() {
    obscuredNotifier.dispose();
    super.dispose();
  }
}
