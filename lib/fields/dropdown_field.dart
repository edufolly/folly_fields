import 'package:folly_fields/controllers/dropdown_editing_controller.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive_form_field.dart';
import 'package:folly_fields/src/field_helpers.dart';
import 'package:material_ui/material_ui.dart';

// TODO(edufolly): Review this class.
class DropdownField<T, I extends Widget> extends ResponsiveFormField<T> {
  final DropdownEditingController<T, I>? controller;

  /// The items of the field. When not null, they replace the items of the
  /// controller.
  final Map<T, I>? items;

  /// Called with the value whenever it changes, by the user or by the
  /// controller.
  final ValueChanged<T?>? onChanged;

  DropdownField({
    String? labelPrefix,
    String? label,
    Widget? labelWidget,
    this.controller,
    FormFieldValidator<T?>? validator,
    FormFieldSetter<T>? onSaved,
    T? initialValue,
    this.items,
    super.enabled,
    AutovalidateMode autoValidateMode = AutovalidateMode.disabled,
    this.onChanged,
    bool required = true,
    bool filled = false,
    Color? fillColor,
    DropdownButtonBuilder? selectedItemBuilder,
    Widget? hint,
    Widget? disabledHint,
    Color? focusColor,
    int elevation = 8,
    TextStyle? style,
    Widget? icon,
    Color? iconDisabledColor,
    Color? iconEnabledColor,
    double iconSize = 24.0,
    bool isDense = true,
    bool isExpanded = false,
    double? itemHeight,
    FocusNode? focusNode,
    bool autofocus = false,
    Color? dropdownColor,
    InputDecoration? decoration,
    EdgeInsets padding = const EdgeInsets.all(8),
    String? hintText,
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
         itemHeight == null || itemHeight >= kMinInteractiveDimension,
         'itemHeight must be null or equal or greater '
         'kMinInteractiveDimension.',
       ),
       assert(
         label == null || labelWidget == null,
         'label or labelWidget must be null.',
       ),
       super(
         initialValue: controller != null ? controller.value : initialValue,
         validator: requiredValidator<T>(
           enabled: enabled,
           required: required,
           isEmpty: (T? value) => value == null,
           validator: validator,
         ),
         onSaved: enabled ? onSaved : null,
         autovalidateMode: autoValidateMode,
         builder: (FormFieldState<T?> field) {
           _DropdownFieldState<T, I> state = field as _DropdownFieldState<T, I>;

           InputDecoration effectiveDecoration = follyInputDecoration(
             field.context,
             decoration: decoration,
             labelPrefix: labelPrefix,
             label: label,
             labelWidget: labelWidget,
             filled: filled,
             fillColor: fillColor,
             counterText: '',
             focusColor: focusColor,
             hintText: hintText,
             contentPadding: contentPadding,
           );

           return Padding(
             padding: padding,
             child: Focus(
               canRequestFocus: false,
               skipTraversal: true,
               // TODO(edufolly): Why is this builder necessary?
               child: Builder(
                 builder: (BuildContext context) {
                   return InputDecorator(
                     decoration: effectiveDecoration.copyWith(
                       errorText: enabled ? field.errorText : null,
                       enabled: enabled,
                     ),
                     isEmpty: state._selected == null,
                     isFocused: Focus.of(context).hasFocus,
                     child: DropdownButtonHideUnderline(
                       child: DropdownButton<T>(
                         items: state._dropdownItems(),
                         selectedItemBuilder: selectedItemBuilder,
                         value: state._selected,
                         hint: hint,
                         disabledHint: disabledHint,
                         onChanged: enabled ? state.didChange : null,
                         elevation: elevation,
                         style: style,
                         icon: icon,
                         iconDisabledColor: iconDisabledColor,
                         iconEnabledColor: iconEnabledColor,
                         iconSize: iconSize,
                         isDense: isDense,
                         isExpanded: isExpanded,
                         itemHeight: itemHeight,
                         focusColor: focusColor,
                         focusNode: focusNode,
                         autofocus: autofocus,
                         dropdownColor: dropdownColor,
                       ),
                     ),
                   );
                 },
               ),
             ),
           );
         },
       );

  @override
  FormFieldState<T> createState() => _DropdownFieldState<T, I>();
}

class _DropdownFieldState<T, I extends Widget> extends FormFieldState<T> {
  DropdownEditingController<T, I>? _controller;

  @override
  DropdownField<T, I> get widget => super.widget as DropdownField<T, I>;

  DropdownEditingController<T, I> get _effectiveController =>
      widget.controller ?? _controller!;

  /// The items of the widget win over the items of the controller.
  Map<T, I> get _items =>
      widget.items ?? _effectiveController.items ?? <T, I>{};

  /// The value, or null when it is not one of the items (DropdownButton
  /// asserts otherwise).
  T? get _selected => _items.containsKey(value) ? value : null;

  List<DropdownMenuItem<T>> _dropdownItems() => _items.entries
      .map(
        (MapEntry<T, I> e) => DropdownMenuItem<T>(value: e.key, child: e.value),
      )
      .toList();

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = DropdownEditingController<T, I>(
        value: widget.initialValue,
        items: widget.items,
      );
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(DropdownField<T, I> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      _controller = swapNotifier<DropdownEditingController<T, I>>(
        oldExternal: oldWidget.controller,
        newExternal: widget.controller,
        internal: _controller,
        create: () =>
            DropdownEditingController<T, I>.fromValue(oldWidget.controller!),
        listener: _handleControllerChanged,
      );
      setValue(_effectiveController.value);
    }

    if (widget.items != null && _controller?.items != widget.items) {
      _controller?.items = widget.items;
    }
  }

  @override
  void didChange(T? value) {
    final bool changed = value != this.value;
    super.didChange(value);
    if (_effectiveController.value != value) {
      _effectiveController.value = value;
    }
    if (changed) {
      widget.onChanged?.call(value);
    }
  }

  @override
  void reset() {
    super.reset();
    setState(() => _effectiveController.value = widget.initialValue);
  }

  void _handleControllerChanged() {
    if (_effectiveController.value != value) {
      didChange(_effectiveController.value);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }
}
