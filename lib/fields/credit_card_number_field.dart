import 'package:flutter/services.dart';
import 'package:folly_fields/fields/validator_field.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/util/credit_card_type.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/credit_card_number_validator.dart';
import 'package:material_ui/material_ui.dart';

/// The number of a credit card, with the mask of its detected type.
///
/// [onSaved] and [onChanged] receive the digits, or null when empty.
/// [required] is checked first; a [validator] replaces the built-in rule for
/// non-empty values.
class CreditCardNumberField extends ResponsiveStateful {
  final String? labelPrefix;
  final String? label;
  final Widget? labelWidget;
  final TextEditingController? controller;
  final String? Function(String? value)? validator;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatter;
  final TextAlign textAlign;
  final void Function(String? value)? onSaved;
  final String? initialValue;
  final bool enabled;
  final AutovalidateMode autoValidateMode;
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
  final void Function(CreditCardType creditCardType)? onTypeChange;
  final String? validatorMessage;
  final void Function()? onTap;
  final Iterable<String>? autofillHints;
  final bool required;

  final void Function(bool valid)? onValid;

  const CreditCardNumberField({
    this.labelPrefix,
    this.label,
    this.labelWidget,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.inputFormatter,
    this.textAlign = TextAlign.start,
    this.onSaved,
    this.initialValue,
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
    this.onTypeChange,
    this.onValid,
    this.validatorMessage,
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
       );

  @override
  State<CreditCardNumberField> createState() => _CreditCardNumberFieldState();
}

class _CreditCardNumberFieldState extends State<CreditCardNumberField> {
  final CreditCardNumberValidator validator = CreditCardNumberValidator();
  TextEditingController? _stateController;
  CreditCardType _notifiedType = CreditCardType.unknown;
  bool isValid = false;

  TextEditingController get effectiveController =>
      widget.controller ?? _stateController!;

  @override
  void initState() {
    super.initState();

    if (widget.controller == null) {
      _stateController = TextEditingController(text: widget.initialValue);
    }

    effectiveController.addListener(onTextChange);

    _syncController();
  }

  @override
  void didUpdateWidget(CreditCardNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller == oldWidget.controller) return;

    TextEditingController oldController =
        (oldWidget.controller ?? _stateController!)
          ..removeListener(onTextChange);

    // The TextFormField listens to the internal controller until it
    // rebuilds, so it is disposed after the frame.
    TextEditingController? disposable;

    if (widget.controller == null) {
      _stateController = TextEditingController.fromValue(oldController.value);
    } else if (oldWidget.controller == null) {
      disposable = oldController;
      _stateController = null;
    }

    effectiveController.addListener(onTextChange);

    _syncController();

    WidgetsBinding.instance.addPostFrameCallback((_) => disposable?.dispose());
  }

  /// Sets the type and the mask from the text of a new controller. The
  /// callbacks may change the parent's state, so they run after the frame.
  void _syncController() {
    _updateType();

    // The mask formatter keeps its own copy of the digits; replace it with
    // the text of the current controller.
    MaskTextInputFormatter formatter =
        validator.inputFormatters!.first as MaskTextInputFormatter;

    String masked = formatter.getMaskedText();
    String text = effectiveController.text;

    formatter.formatEditUpdate(
      TextEditingValue(
        text: masked,
        selection: TextSelection(baseOffset: 0, extentOffset: masked.length),
      ),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notify();
    });
  }

  void _updateType() {
    CreditCardType type = CreditCardType.detectType(effectiveController.text);
    if (validator.type != type) validator.type = type;
  }

  void onTextChange() {
    _updateType();
    _notify();
  }

  void _notify() {
    if (_notifiedType != validator.type) {
      _notifiedType = validator.type;
      widget.onTypeChange?.call(validator.type);
    }

    bool valid = validator.isValid(effectiveController.text);
    if (isValid != valid) {
      isValid = valid;
      widget.onValid?.call(isValid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValidatorField(
      abstractValidator: validator,
      validatorMessage: widget.validatorMessage,
      labelPrefix: widget.labelPrefix,
      label: widget.label,
      labelWidget: widget.labelWidget,
      controller: effectiveController,
      validator: widget.validator,
      obscureText: widget.obscureText,
      inputFormatter: widget.inputFormatter,
      textAlign: widget.textAlign,
      maxLength: validator.type.mask.length,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autoValidateMode: widget.autoValidateMode,
      onChanged: widget.onChanged,
      focusNode: widget.focusNode,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      textCapitalization: widget.textCapitalization,
      scrollPadding: widget.scrollPadding,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      readOnly: widget.readOnly,
      style: widget.style,
      decoration: widget.decoration,
      padding: widget.padding,
      hintText: widget.hintText,
      contentPadding: widget.contentPadding,
      counterText: widget.counterText,
      prefix: widget.prefix,
      prefixIcon: widget.prefixIcon,
      suffix: widget.suffix,
      suffixIcon: widget.suffixIcon,
      onTap: widget.onTap,
      autofillHints: widget.autofillHints,
      required: widget.required,
    );
  }

  @override
  void dispose() {
    effectiveController.removeListener(onTextChange);
    _stateController?.dispose();
    super.dispose();
  }
}
