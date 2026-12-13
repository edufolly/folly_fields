// Helpers shared by the fields. Internal: not exported by the package.

import 'package:flutter/widgets.dart';
import 'package:folly_fields/util/folly_messages.dart';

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

/// [value] limited to the range from [first] to [last].
DateTime clampDate(DateTime value, DateTime first, DateTime last) {
  if (value.isBefore(first)) return first;
  if (value.isAfter(last)) return last;
  return value;
}
