import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/folly_utils.dart';
import 'package:folly_fields/validators/date_time_validator.dart';

/// Validates, parses and formats a date with [dateFormat].
class DateValidator extends DateTimeValidator {
  static const String defaultDateFormat = 'dd/MM/yyyy';
  static const String defaultMask = 'B#/D#/####';

  DateValidator({
    super.locale,
    super.dateFormat = defaultDateFormat,
    super.mask = defaultMask,
  });

  @override
  String? valid(String? value) {
    if (value == null || value.trim().isEmpty) {
      return FollyMessages.current.dateRequired;
    }

    if (parse(value) != null) return null;

    // With the default format, tell which part is wrong.
    if (dateFormat == defaultDateFormat) {
      return FollyUtils.validDate(value.trim()) ??
          FollyMessages.current.dateInvalid;
    }

    return FollyMessages.current.dateInvalid;
  }
}
