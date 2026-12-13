import 'package:folly_fields/controllers/date_time_editing_controller.dart';
import 'package:folly_fields/extensions/date_time_extension.dart';
import 'package:folly_fields/fields/base_stateful_field.dart';
import 'package:folly_fields/src/field_helpers.dart';
import 'package:material_ui/material_ui.dart';

class DateTimeField
    extends BaseStatefulField<DateTime, DateTimeEditingController> {
  final TimePickerEntryMode initialTimeEntryMode;
  final DatePickerEntryMode initialDateEntryMode;
  final DatePickerMode initialDatePickerMode;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// The locale of the date format. Null uses the current `intl` locale.
  final String? locale;
  final String dateFormat;
  final String mask;

  const DateTimeField({
    this.initialTimeEntryMode = TimePickerEntryMode.dial,
    this.initialDateEntryMode = DatePickerEntryMode.calendar,
    this.initialDatePickerMode = DatePickerMode.day,
    this.firstDate,
    this.lastDate,
    this.locale,
    this.dateFormat = 'dd/MM/yyyy HH:mm',
    this.mask = 'B#/D#/#### A#:C#',
    super.suffixIconData = Icons.calendar_month,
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
  DateTimeEditingController createController(DateTime? value) =>
      DateTimeEditingController(
        value: value,
        locale: locale,
        dateFormat: dateFormat,
        mask: mask,
      );

  @override
  Future<DateTime?> selectData({
    required BuildContext context,
    required DateTimeEditingController controller,
  }) async {
    final DateTime first = firstDate ?? DateTime(1900);
    final DateTime last = lastDate ?? DateTime(2100);

    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: clampDate(controller.data ?? DateTime.now(), first, last),
      firstDate: first,
      lastDate: last,
      initialEntryMode: initialDateEntryMode,
      initialDatePickerMode: initialDatePickerMode,
    );

    if (selectedDate == null || !context.mounted) return null;

    TimeOfDay initialTime = TimeOfDay.now();

    try {
      initialTime = TimeOfDay.fromDateTime(controller.data ?? DateTime.now());
    } on Exception catch (_) {
      // Do nothing.
    }

    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      initialEntryMode: initialTimeEntryMode,
    );

    if (selectedTime == null) return null;

    return selectedDate.mergeStart(time: selectedTime);
  }
}
