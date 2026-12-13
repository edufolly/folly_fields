import 'package:folly_fields/controllers/date_editing_controller.dart';
import 'package:folly_fields/fields/base_stateful_field.dart';
import 'package:material_ui/material_ui.dart';

class DateField extends BaseStatefulField<DateTime, DateEditingController> {
  final DatePickerEntryMode initialEntryMode;
  final DatePickerMode initialDatePickerMode;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// The locale of the date format. Null uses the current `intl` locale.
  final String? locale;
  final String dateFormat;
  final String mask;

  const DateField({
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.initialDatePickerMode = DatePickerMode.day,
    this.firstDate,
    this.lastDate,
    this.locale,
    this.dateFormat = 'dd/MM/yyyy',
    this.mask = 'B#/D#/####',
    super.suffixIconData = Icons.calendar_today,
    super.labelPrefix,
    super.label,
    super.labelWidget,
    super.controller,
    super.validator,
    super.textAlign = TextAlign.start,
    super.onSaved,
    super.initialValue,
    super.enabled = true,
    super.autoValidateMode = AutovalidateMode.disabled,
    super.onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
    super.scrollPadding = const EdgeInsets.all(20),
    super.enableInteractiveSelection = true,
    super.readOnly = false,
    super.style,
    super.decoration,
    super.padding = const EdgeInsets.all(8),
    super.hintText,
    super.contentPadding,
    super.counterText,
    super.prefix,
    super.prefixIcon,
    super.onTap,
    super.required = true,
    super.clearOnCancel = false,
    super.clearable,
    super.lostFocus,
    super.sizeExtraSmall,
    super.sizeSmall,
    super.sizeMedium,
    super.sizeLarge,
    super.sizeExtraLarge,
    super.minHeight,
    super.key,
  }) : super(maxLength: mask.length);

  @override
  DateEditingController createController(DateTime? value) =>
      DateEditingController(
        value: value,
        locale: locale,
        dateFormat: dateFormat,
        mask: mask,
      );

  @override
  Future<DateTime?> selectData({
    required BuildContext context,
    required DateEditingController controller,
  }) {
    final DateTime first = firstDate ?? DateTime(1900);
    final DateTime last = lastDate ?? DateTime(2100);

    return showDatePicker(
      context: context,
      initialDate: clampDate(controller.data ?? DateTime.now(), first, last),
      firstDate: first,
      lastDate: last,
      initialEntryMode: initialEntryMode,
      initialDatePickerMode: initialDatePickerMode,
    );
  }
}

/// [value] limited to the range from [first] to [last].
DateTime clampDate(DateTime value, DateTime first, DateTime last) {
  if (value.isBefore(first)) return first;
  if (value.isAfter(last)) return last;
  return value;
}
