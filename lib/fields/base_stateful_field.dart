import 'package:folly_fields/controllers/validator_editing_controller.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/responsive/responsive_form_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:material_ui/material_ui.dart';

abstract class BaseStatefulField<T, C extends ValidatorEditingController<T?>>
    extends ResponsiveStateful {
  /// Whether the field must have a value. When empty, the field shows the
  /// message of its validator for the empty text, or
  /// [FollyMessages.fieldRequired].
  final bool required;
  final String? labelPrefix;
  final String? label;
  final Widget? labelWidget;
  final C? controller;

  // Keyboard

  /// Runs after the field checks that it is not empty (see [required]) and
  /// that its text converts to a value, so it receives a valid value. A
  /// disabled field has no validator.
  final FormFieldValidator<T?>? validator;

  // minLines
  // maxLines
  // obscureText
  // inputFormatter
  final TextAlign textAlign;
  final int? maxLength;
  final FormFieldSetter<T?>? onSaved;
  final T? initialValue;
  final bool enabled;
  final AutovalidateMode autoValidateMode;

  /// Called with the value whenever it changes: by typing, by the picker, by
  /// the clear button or by the controller.
  final ValueChanged<T?>? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String?>? onFieldSubmitted;

  // autocorrect
  // enableSuggestions
  // textCapitalization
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

  // TODO(edufolly): Document
  final Widget Function(BuildContext context, T? value, Widget? prefixIcon)?
  updatePrefixIcon;
  final Widget? suffix;
  final Widget? suffixIcon;

  // TODO(edufolly): Remove
  // @Deprecated('Remove this field')
  final IconData? suffixIconData;
  final VoidCallback? onTap;

  /// Whether cancelling the picker clears the field. Defaults to false: cancel
  /// keeps the value.
  final bool clearOnCancel;

  /// Whether the field shows a button that clears its value. Null means
  /// `!required`.
  final bool? clearable;
  final void Function(T?)? lostFocus;

  const BaseStatefulField({
    this.required = true,
    this.labelPrefix,
    this.label,
    this.labelWidget,
    this.controller,
    this.validator,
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
    this.updatePrefixIcon,
    this.suffix,
    this.suffixIcon,
    this.suffixIconData,
    this.onTap,
    this.clearOnCancel = false,
    this.clearable,
    this.lostFocus,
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

  bool get isClearable => clearable ?? !required;

  C createController(T? value);

  Future<T?> selectData({
    required BuildContext context,
    required C controller,
  }) async => null;

  @override
  State<BaseStatefulField<T, C>> createState() =>
      _BaseStatefulFieldState<T, C>();
}

class _BaseStatefulFieldState<T, C extends ValidatorEditingController<T?>>
    extends State<BaseStatefulField<T, C>> {
  C? _controller;
  FocusNode? _focusNode;

  ValueNotifier<T?>? _updatePrefixIconNotifier;

  T? _lastValue;
  bool _hasText = false;

  C get _effectiveController => widget.controller ?? _controller!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();

    if (widget.controller == null) {
      _controller = widget.createController(widget.initialValue);
    }
    _effectiveController.addListener(_controllerListener);
    _syncController();

    if (widget.focusNode == null) {
      _focusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocus);

    if (widget.updatePrefixIcon != null) {
      _updatePrefixIconNotifier = ValueNotifier<T?>(_lastValue);
    }
  }

  @override
  void didUpdateWidget(BaseStatefulField<T, C> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      _controller = swapNotifier<C>(
        oldExternal: oldWidget.controller,
        newExternal: widget.controller,
        internal: _controller,
        create: () =>
            widget.createController(null)..text = oldWidget.controller!.text,
        listener: _controllerListener,
      );
      _syncController();
      _updatePrefixIconNotifier?.value = _lastValue;
    }

    _focusNode = swapNotifier<FocusNode>(
      oldExternal: oldWidget.focusNode,
      newExternal: widget.focusNode,
      internal: _focusNode,
      create: FocusNode.new,
      listener: _handleFocus,
    );
  }

  void _syncController() {
    _lastValue = _effectiveController.data;
    _hasText = _effectiveController.text.isNotEmpty;
  }

  void _controllerListener() {
    bool hasText = _effectiveController.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }

    T? value = _effectiveController.data;
    if (value == _lastValue) return;

    _lastValue = value;
    _updatePrefixIconNotifier?.value = value;
    widget.onChanged?.call(value);
  }

  void _handleFocus() {
    if (_effectiveFocusNode.hasFocus) {
      // TODO(edufolly): Create a property to set up.
      _effectiveController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _effectiveController.text.length,
      );
    }

    if (widget.lostFocus != null && !_effectiveFocusNode.hasFocus) {
      widget.lostFocus?.call(_effectiveController.data);
    }
  }

  Future<void> _select() async {
    try {
      T? value = await widget.selectData(
        context: context,
        controller: _effectiveController,
      );

      if (!mounted) return;

      if (value != null || widget.clearOnCancel) {
        _effectiveController.data = value;
      }

      if (_effectiveFocusNode.canRequestFocus) {
        _effectiveFocusNode.requestFocus();
      }
    } on Exception catch (e, s) {
      debugPrintStack(label: e.toString(), stackTrace: s);
    }
  }

  void _clear() => _effectiveController.data = null;

  String? _validate(String? text) {
    AbstractValidator<T?> validator = _effectiveController.validator;

    if (text == null || text.isEmpty) {
      if (!widget.required) return null;

      return validator.valid('') ?? FollyMessages.current.fieldRequired;
    }

    String? message = validator.valid(text);

    if (message != null) return message;

    return widget.validator?.call(validator.parse(text));
  }

  Widget? _prefixIcon() {
    if (_updatePrefixIconNotifier == null) {
      return widget.prefixIcon;
    }

    return ValueListenableBuilder<T?>(
      valueListenable: _updatePrefixIconNotifier!,
      builder: (BuildContext context, T? value, _) =>
          widget.updatePrefixIcon!(context, value, widget.prefixIcon),
    );
  }

  Widget? _suffixIcon() {
    final bool editable = widget.enabled && !widget.readOnly;

    final Widget? pickerButton = widget.suffixIconData == null
        ? widget.suffixIcon
        : IconButton(
            icon: Icon(widget.suffixIconData),
            onPressed: editable ? _select : null,
          );

    if (!widget.isClearable || !editable || !_hasText) {
      return pickerButton;
    }

    final Widget clearButton = IconButton(
      icon: const Icon(Icons.clear),
      tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
      onPressed: _clear,
    );

    if (pickerButton == null) {
      return clearButton;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[clearButton, pickerButton],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final TextStyle? effectiveStyle =
        (widget.style ?? theme.textTheme.titleMedium)?.copyWith(
          color: (!widget.enabled || widget.readOnly)
              ? theme.disabledColor
              : null,
        );

    final InputDecoration effectiveDecoration =
        follyInputDecoration(
          context,
          decoration: widget.decoration,
          labelPrefix: widget.labelPrefix,
          label: widget.label,
          labelWidget: widget.labelWidget,
          prefix: widget.prefix,
          prefixIcon: _prefixIcon(),
          counterText: widget.counterText,
          enabled: widget.enabled,
          hintText: widget.hintText,
          contentPadding: widget.contentPadding,
        ).copyWith(
          suffix: widget.suffixIconData == null ? widget.suffix : null,
          suffixIcon: _suffixIcon(),
        );

    return Padding(
      padding: widget.padding,
      child: TextFormField(
        controller: _effectiveController,
        keyboardType: _effectiveController.validator.keyboard,
        decoration: effectiveDecoration,
        validator: widget.enabled ? _validate : null,
        minLines: 1,
        inputFormatters: _effectiveController.validator.inputFormatters,
        textAlign: widget.textAlign,
        maxLength: widget.maxLength,
        onSaved: (String? value) => widget.enabled && widget.onSaved != null
            ? widget.onSaved!(_effectiveController.validator.parse(value))
            : null,
        enabled: widget.enabled,
        autovalidateMode: widget.autoValidateMode,
        focusNode: _effectiveFocusNode,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onFieldSubmitted,
        autocorrect: false,
        enableSuggestions: false,
        scrollPadding: widget.scrollPadding,
        enableInteractiveSelection: widget.enableInteractiveSelection,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        style: effectiveStyle,
      ),
    );
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_controllerListener);

    _effectiveFocusNode.removeListener(_handleFocus);

    _controller?.dispose();
    _focusNode?.dispose();
    _updatePrefixIconNotifier?.dispose();

    super.dispose();
  }
}
