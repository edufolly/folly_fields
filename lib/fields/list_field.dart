import 'package:folly_fields/controllers/list_field_controller.dart';
import 'package:folly_fields/extensions/list_extension.dart';
import 'package:folly_fields/fields/folly_input_decoration.dart';
import 'package:folly_fields/responsive/responsive_form_field.dart';
import 'package:folly_fields/src/field_helpers.dart';
import 'package:folly_fields/src/scope_extension.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/widgets/folly_dialogs.dart';
import 'package:material_ui/material_ui.dart';

class ListField<T> extends ResponsiveFormField<List<T>> {
  final ListFieldController<T>? controller;
  final FocusNode? focusNode;
  final Widget? Function(
    BuildContext context,
    T model, {
    required bool enabled,
  })?
  getLeading;
  final Widget? Function(
    BuildContext context,
    T model, {
    required bool enabled,
  })?
  getTitle;
  final Widget? Function(
    BuildContext context,
    T model, {
    required bool enabled,
  })?
  getSubtitle;
  final IconData addButtonIcon;
  final String? addButtonLabel;
  final Future<List<T>?> Function(BuildContext context, List<T> data)?
  addButtonOnTap;
  final bool Function(T model)? canDelete;
  final IconData deleteIcon;
  final String Function(BuildContext context, T model)? deleteMessage;
  final String? deleteDefaultMessage;
  final Future<T?> Function(BuildContext context, T model)? itemOnTap;
  final int Function(T a, T b)? sort;

  /// Called with the list whenever it changes, by the buttons or by the
  /// controller.
  final ValueChanged<List<T>>? onChanged;

  ListField({
    this.controller,
    this.focusNode,
    this.onChanged,
    bool required = true,
    this.getLeading,
    this.getTitle,
    this.getSubtitle,
    String? labelPrefix,
    String? label,
    Widget? labelWidget,
    FormFieldValidator<List<T>?>? validator,
    FormFieldSetter<List<T>>? onSaved,
    List<T>? initialValue,
    super.enabled,
    super.autovalidateMode = AutovalidateMode.disabled,
    InputDecoration? decoration,
    EdgeInsets padding = const EdgeInsets.all(8),
    EdgeInsets? contentPadding,
    bool showAddButton = true,
    this.addButtonIcon = Icons.add,
    this.addButtonLabel,
    this.addButtonOnTap,
    this.canDelete,
    this.deleteIcon = Icons.delete,
    this.deleteMessage,
    this.deleteDefaultMessage,
    this.itemOnTap,
    this.sort,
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
         initialValue: controller != null ? controller.value : initialValue,
         validator: requiredValidator<List<T>>(
           enabled: enabled,
           required: required,
           isEmpty: (List<T>? value) => value == null || value.isEmpty,
           validator: validator,
         ),
         onSaved: enabled ? onSaved : null,
         builder: (FormFieldState<List<T>?> field) {
           final _ListFieldState<T> state = field as _ListFieldState<T>;

           final bool hasFocus = state._effectiveFocusNode.hasFocus;

           final InputDecoration effectiveDecoration = follyInputDecoration(
             state.context,
             decoration: decoration,
             labelPrefix: labelPrefix,
             label: label,
             labelWidget: labelWidget,
             counterText: '',
             contentPadding: contentPadding,
           ).copyWith(enabled: enabled, errorText: state.errorText);

           return Padding(
             padding: padding,
             child: Focus(
               focusNode: state._effectiveFocusNode,
               canRequestFocus: enabled,
               skipTraversal: !enabled,
               child: MouseRegion(
                 // cursor: enabled
                 //     ? SystemMouseCursors.click
                 //     : SystemMouseCursors.basic,
                 onEnter: (_) => state.hovering(enter: true),
                 onExit: (_) => state.hovering(enter: false),
                 child: InputDecorator(
                   decoration: effectiveDecoration,
                   isFocused: hasFocus,
                   isHovering: state._isHovering,
                   child: ValueListenableBuilder<List<T>>(
                     valueListenable: state._effectiveController,
                     builder: (_, List<T> value, _) {
                       return Column(
                         mainAxisSize: MainAxisSize.min,
                         crossAxisAlignment: CrossAxisAlignment.stretch,
                         children: <Widget>[
                           /// Add Button
                           if (showAddButton)
                             _ListAddButton<T>(state, sort, enabled: enabled),

                           /// List Items
                           ...value.map(
                             (T model) => _ListItem<T>(
                               context: state.context,
                               widget: state.widget,
                               focusNode: state._effectiveFocusNode,
                               model: model,
                               enabled: enabled,
                               onRemove: (T model) => state.didChange(
                                 List<T>.of(state.value ?? <T>[])
                                   ..remove(model),
                               ),
                               onTap: isNull(state.widget.itemOnTap) && !enabled
                                   ? null
                                   : (T model) async {
                                       final T? newModel = await state
                                           .widget
                                           .itemOnTap
                                           ?.call(state.context, model);

                                       if (newModel == null || !state.mounted) {
                                         return;
                                       }

                                       final List<T> list = List<T>.of(
                                         state.value ?? <T>[],
                                       );

                                       final int index = list.indexOf(model);

                                       if (index >= 0) list[index] = newModel;

                                       if (sort != null) list.sort(sort);

                                       state.didChange(list);
                                     },
                             ),
                           ),
                         ].intersperse(const Divider()),
                       );
                     },
                   ),
                 ),
               ),
             ),
           );
         },
       );

  @override
  FormFieldState<List<T>> createState() => _ListFieldState<T>();
}

class _ListAddButton<T> extends StatelessWidget {
  final _ListFieldState<T> state;
  final int Function(T a, T b)? sort;
  final bool enabled;

  const _ListAddButton(
    this.state,
    this.sort, {
    required this.enabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: FilledButton.icon(
        icon: Icon(state.widget.addButtonIcon),
        label: Text(
          state.widget.addButtonLabel ?? FollyMessages.of(context).listAdd,
        ),
        onPressed: isNull(state.widget.addButtonOnTap) || !enabled
            ? null
            : () async {
                state._effectiveFocusNode.requestFocus();

                final List<T>? newItems = await state.widget.addButtonOnTap
                    ?.call(state.context, List<T>.of(state.value ?? <T>[]));

                if (isNotNull(newItems) && state.mounted) {
                  final List<T> list = List<T>.of(newItems!);

                  if (sort != null) list.sort(sort);

                  state.didChange(list);
                }
              },
      ),
    );
  }
}

class _ListItem<T> extends StatelessWidget {
  final BuildContext context;
  final ListField<T> widget;
  final T model;
  final bool enabled;
  final void Function(T model) onRemove;
  final FocusNode? focusNode;
  final Future<void> Function(T model)? onTap;

  const _ListItem({
    required this.context,
    required this.widget,
    required this.model,
    required this.enabled,
    required this.onRemove,
    this.focusNode,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: enabled,
      onTap: onTap != null && enabled ? () => onTap?.call(model) : null,
      leading: widget.getLeading?.call(context, model, enabled: enabled),
      title:
          widget.getTitle?.call(context, model, enabled: enabled) ??
          Text(model.toString()),
      subtitle: widget.getSubtitle?.call(context, model, enabled: enabled),
      trailing: (widget.canDelete?.call(model) ?? true)
          ? IconButton(
              icon: Icon(widget.deleteIcon),
              onPressed: enabled
                  ? () async {
                      focusNode?.requestFocus();

                      final bool go = await FollyDialogs.yesNoDialog(
                        context: context,
                        message:
                            widget.deleteMessage?.call(context, model) ??
                            widget.deleteDefaultMessage ??
                            FollyMessages.of(context).listDeleteConfirm,
                      );

                      if (go) onRemove(model);
                    }
                  : null,
            )
          : null,
    );
  }
}

class _ListFieldState<T> extends FormFieldState<List<T>> {
  ListFieldController<T>? _controller;
  FocusNode? _focusNode;
  bool _isHovering = false;

  @override
  ListField<T> get widget => super.widget as ListField<T>;

  ListFieldController<T> get _effectiveController =>
      widget.controller ?? _controller!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    if (isNull(widget.controller)) {
      _controller = ListFieldController<T>(value: widget.initialValue);
    }
    _effectiveController.addListener(_handleControllerChanged);
    setValue(_effectiveController.value);

    if (isNull(widget.focusNode)) {
      _focusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(ListField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      _controller = swapNotifier<ListFieldController<T>>(
        oldExternal: oldWidget.controller,
        newExternal: widget.controller,
        internal: _controller,
        create: () => ListFieldController<T>.fromValue(oldWidget.controller!),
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

  @override
  void didChange(List<T>? value) {
    final bool changed = value != this.value;
    super.didChange(value);
    if (_effectiveController.value != value) {
      _effectiveController.value = value ?? <T>[];
    }
    if (changed) {
      widget.onChanged?.call(value ?? <T>[]);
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
    final List<T> initial = widget.initialValue ?? <T>[];
    setValue(initial);
    _effectiveController.value = initial;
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
