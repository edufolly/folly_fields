import 'package:flutter/services.dart';
import 'package:folly_fields/extensions/scope_extension.dart';
import 'package:folly_fields/util/folly_utils.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';
import 'package:material_ui/material_ui.dart';

class TimeValidator extends AbstractValidator<TimeOfDay> {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    'A': RegExp('[0-2]'),
    'B': RegExp('[0-9]'),
    'C': RegExp('[0-5]'),
  };

  TimeValidator()
    : super(<TextInputFormatter>[
        MaskTextInputFormatter(mask: 'AB:CB', filter: _filter),
      ]);

  @override
  String? format(TimeOfDay? value) => value?.let(
    (TimeOfDay it) =>
        '${it.hour.toString().padLeft(2, '0')}'
        ':${it.minute.toString().padLeft(2, '0')}',
  );

  @override
  String? strip(String? value) => value;

  @override
  bool isValid(String? value) => valid(value) == null;

  @override
  TextInputType get keyboard => TextInputType.datetime;

  @override
  TimeOfDay? parse(String? value) {
    if (value != null && isValid(value)) {
      List<String> parts = value.split(':');
      if (parts.length == 2) {
        return TimeOfDay(
          hour: int.parse(parts.first),
          minute: int.parse(parts.last),
        );
      }
    }

    return null;
  }

  @override
  String? valid(String? value) => FollyUtils.validTime(value);

  String? formatDateTime(DateTime? dateTime) =>
      dateTime?.let((DateTime it) => format(TimeOfDay.fromDateTime(it)));
}
