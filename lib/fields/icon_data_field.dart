import 'package:folly_fields/controllers/icon_data_external_field_controller.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive_form_field.dart';
import 'package:folly_fields/src/field_helpers.dart';
import 'package:folly_fields/src/scope_extension.dart';
import 'package:material_ui/material_ui.dart';

class IconDataField extends ResponsiveFormField<IconData> {
  final IconDataExternalFieldController? controller;
  final FocusNode? focusNode;
  final String Function(IconData value) iconLabel;
  final Future<IconData?> Function(BuildContext context, IconData? data)
  selection;
  final bool clearOnCancel;

  /// Called with the value whenever it changes, by the selection or by the
  /// controller.
  final ValueChanged<IconData?>? onChanged;

  IconDataField({
    required this.iconLabel,
    required this.selection,
    this.controller,
    this.focusNode,
    this.clearOnCancel = false,
    this.onChanged,
    bool required = true,
    String? labelPrefix,
    String? label,
    Widget? labelWidget,
    FormFieldSetter<IconData>? onSaved,
    FormFieldValidator<IconData>? validator,
    IconData? initialValue,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.disabled,
    TextStyle? style,
    double? iconSize,
    InputDecoration? decoration,
    EdgeInsets padding = const EdgeInsets.all(8),
    Widget? suffixIcon = const Icon(Icons.search),
    EdgeInsets? contentPadding,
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
         initialValue: controller?.value ?? initialValue,
         validator: requiredValidator<IconData>(
           enabled: enabled,
           required: required,
           isEmpty: (IconData? value) => value == null,
           validator: validator,
         ),
         onSaved: enabled ? onSaved : null,
         builder: (FormFieldState<IconData> field) {
           _IconDataExternalFieldState state =
               field as _IconDataExternalFieldState;

           final ThemeData theme = Theme.of(state.context);

           final bool hasFocus = state._effectiveFocusNode.hasFocus;

           final Color? color = enabled
               ? hasFocus
                     ? theme.colorScheme.primary
                     : null
               : theme.disabledColor;

           final TextStyle? effectiveStyle =
               (style ??
                       theme.textTheme.titleMedium?.copyWith(
                         color: theme.colorScheme.onSurfaceVariant,
                       ))
                   ?.copyWith(color: color);

           final InputDecoration effectiveDecoration =
               follyInputDecoration(
                 state.context,
                 decoration: decoration,
                 labelPrefix: labelPrefix,
                 label: label,
                 labelWidget: labelWidget,
                 counterText: '',
                 contentPadding: contentPadding,
                 suffixIcon: suffixIcon,
               ).copyWith(
                 prefixIcon: state.value != null
                     ? Icon(state.value, size: iconSize, color: color)
                     : null,
                 enabled: enabled,
                 errorText: state.errorText,
               );

           return Padding(
             padding: padding,
             child: Focus(
               focusNode: state._effectiveFocusNode,
               canRequestFocus: enabled,
               skipTraversal: !enabled,
               child: MouseRegion(
                 cursor: enabled
                     ? SystemMouseCursors.click
                     : SystemMouseCursors.basic,
                 onEnter: (_) => state.hovering(enter: true),
                 onExit: (_) => state.hovering(enter: false),
                 child: GestureDetector(
                   onTap: enabled ? state._handleTap : null,
                   child: InputDecorator(
                     decoration: effectiveDecoration,
                     isEmpty: state.value == null,
                     isFocused: hasFocus,
                     isHovering: state._isHovering,
                     child: isNull(state.value)
                         ? null
                         : Text(iconLabel(state.value!), style: effectiveStyle),
                   ),
                 ),
               ),
             ),
           );
         },
       );

  @override
  FormFieldState<IconData> createState() => _IconDataExternalFieldState();
}

class _IconDataExternalFieldState extends FormFieldState<IconData> {
  IconDataExternalFieldController? _controller;
  FocusNode? _focusNode;
  bool _isHovering = false;

  @override
  IconDataField get widget => super.widget as IconDataField;

  IconDataExternalFieldController get _effectiveController =>
      widget.controller ?? _controller!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    if (isNull(widget.controller)) {
      _controller = IconDataExternalFieldController(value: widget.initialValue);
    }
    _effectiveController.addListener(_handleControllerChanged);

    if (isNull(widget.focusNode)) {
      _focusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(IconDataField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      _controller = swapNotifier<IconDataExternalFieldController>(
        oldExternal: oldWidget.controller,
        newExternal: widget.controller,
        internal: _controller,
        create: () =>
            IconDataExternalFieldController.fromValue(oldWidget.controller!),
        listener: _handleControllerChanged,
      );
      setValue(_effectiveController.value);
    }

    _focusNode = swapNotifier<FocusNode>(
      oldExternal: oldWidget.focusNode,
      newExternal: widget.focusNode,
      internal: _focusNode,
      create: FocusNode.new,
      listener: _handleFocusChanged,
    );
  }

  void hovering({required bool enter}) => setState(() => _isHovering = enter);

  Future<void> _handleTap() async {
    _effectiveFocusNode.requestFocus();

    final IconData? newValue = await widget.selection(context, value);

    if (!mounted || (newValue == null && !widget.clearOnCancel)) {
      return;
    }

    didChange(newValue);
  }

  @override
  void didChange(IconData? value) {
    final bool changed = value != this.value;
    super.didChange(value);
    if (_effectiveController.value != value) {
      _effectiveController.value = value;
    }
    if (changed) {
      widget.onChanged?.call(value);
    }
  }

  void _handleControllerChanged() {
    if (_effectiveController.value != value) {
      didChange(_effectiveController.value);
    }
  }

  void _handleFocusChanged() => setState(() {});

  @override
  void reset() {
    super.reset();
    _effectiveController.value = widget.initialValue;
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _controller?.dispose();

    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _focusNode?.dispose();

    super.dispose();
  }
}
