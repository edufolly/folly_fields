import 'package:flutter/widgets.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/util/folly_messages.dart';

abstract class ResponsiveFormField<T> extends FormField<T> with Responsive {
  @override
  final int? sizeExtraSmall;

  @override
  final int? sizeSmall;

  @override
  final int? sizeMedium;

  @override
  final int? sizeLarge;

  @override
  final int? sizeExtraLarge;

  @override
  final double? minHeight;

  ResponsiveFormField({
    required super.builder,
    super.onSaved,
    super.validator,
    super.initialValue,
    super.enabled = true,
    super.autovalidateMode,
    super.restorationId,
    this.sizeExtraSmall,
    this.sizeSmall,
    this.sizeMedium,
    this.sizeLarge,
    this.sizeExtraLarge,
    this.minHeight,
    super.key,
  }) : assert(
         sizeExtraSmall == null || sizeExtraSmall >= 0,
         'sizeExtraSmall must be equal or greater than zero.',
       ),
       assert(
         sizeSmall == null || sizeSmall >= 0,
         'sizeSmall must be equal or greater than zero.',
       ),
       assert(
         sizeMedium == null || sizeMedium >= 0,
         'sizeMedium must be equal or greater than zero.',
       ),
       assert(
         sizeLarge == null || sizeLarge >= 0,
         'sizeLarge must be equal or greater than zero.',
       ),
       assert(
         sizeExtraLarge == null || sizeExtraLarge >= 0,
         'sizeExtraLarge must be equal or greater than zero.',
       ),
       assert(
         minHeight == null || minHeight >= 0,
         'minHeight must be equal or greater than zero.',
       );
}

/// The validator of a non-text field, following the order of every field:
///
/// 1. Disabled: no validator.
/// 2. Empty ([isEmpty]): valid when not [required]; otherwise
///    [FollyMessages.fieldRequired].
/// 3. Then [validator], with the value.
FormFieldValidator<V>? requiredValidator<V>({
  required bool enabled,
  required bool required,
  required bool Function(V? value) isEmpty,
  FormFieldValidator<V>? validator,
}) {
  if (!enabled) return null;

  return (V? value) {
    if (isEmpty(value)) {
      return required ? FollyMessages.current.fieldRequired : null;
    }

    return validator?.call(value);
  };
}

/// Moves [listener] when a field swaps its external notifier (a controller or
/// a focus node) and returns the internal notifier to use from now on.
///
/// Going from external to none creates an internal notifier with [create],
/// which should copy the old external value. Going from none to external
/// disposes the internal one.
N? swapNotifier<N extends ChangeNotifier>({
  required N? oldExternal,
  required N? newExternal,
  required N? internal,
  required N Function() create,
  required VoidCallback listener,
}) {
  if (identical(oldExternal, newExternal)) return internal;

  (oldExternal ?? internal)?.removeListener(listener);

  N? newInternal = internal;

  if (newExternal == null) {
    newInternal ??= create();
  } else {
    internal?.dispose();
    newInternal = null;
  }

  (newExternal ?? newInternal)?.addListener(listener);

  return newInternal;
}
