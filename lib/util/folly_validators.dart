import 'package:folly_fields/util/decimal.dart';
import 'package:folly_fields/util/folly_messages.dart';

// TODO(edufolly): Move to extensions?
class FollyValidators {
  static String? allowAll(dynamic value) => null;

  static String? decimalGTEZero(Decimal? decimal, {String? msg}) =>
      decimal != null && decimal.doubleValue >= 0
      ? null
      : msg ?? FollyMessages.current.valueGteZero;

  static String? decimalGTZero(Decimal? decimal, {String? msg}) =>
      decimal != null && decimal.doubleValue > 0
      ? null
      : msg ?? FollyMessages.current.valueGtZero;

  static String? decimalLTZero(Decimal? decimal, {String? msg}) =>
      decimal != null && decimal.doubleValue < 0
      ? null
      : msg ?? FollyMessages.current.valueLtZero;

  static String? decimalLTEZero(Decimal? decimal, {String? msg}) =>
      decimal != null && decimal.doubleValue <= 0
      ? null
      : msg ?? FollyMessages.current.valueLteZero;

  static String? stringNotEmpty(String? string, {String? msg}) =>
      string != null && string.isNotEmpty
      ? null
      : msg ?? FollyMessages.current.stringNotEmpty;

  static String? stringNotBlank(String? string, {String? msg}) =>
      string != null && string.trim().isNotEmpty
      ? null
      : msg ?? FollyMessages.current.stringNotBlank;

  static String? stringNullNotEmpty(String? string, {String? msg}) =>
      string == null || string.isNotEmpty
      ? null
      : msg ?? FollyMessages.current.stringNullNotEmpty;

  static String? stringNullNotBlank(String? string, {String? msg}) =>
      string == null || string.trim().isNotEmpty
      ? null
      : msg ?? FollyMessages.current.stringNullNotBlank;

  static String? notNull(dynamic value, {String? msg}) {
    final String message = msg ?? FollyMessages.current.notNull;

    return switch (value) {
      null => message,
      Iterable<dynamic> _ =>
        value.length == 1 && notNull(value.first, msg: message) != null
            ? message
            : null,
      Map<dynamic, dynamic> _ =>
        value.length == 1 &&
                (notNull(value.keys.first, msg: message) != null ||
                    notNull(value.values.first, msg: message) != null)
            ? message
            : null,
      _ => null,
    };
  }

  static String? notEmpty(dynamic value, {String? msg}) {
    final String message = msg ?? FollyMessages.current.stringNotEmpty;

    return switch (value) {
      null => message,
      Iterable<dynamic> _ =>
        value.isEmpty || notEmpty(value.first, msg: message) != null
            ? message
            : null,
      Map<dynamic, dynamic> _ =>
        value.isEmpty ||
                notEmpty(value.keys.first, msg: message) != null ||
                notEmpty(value.values.first, msg: message) != null
            ? message
            : null,
      _ => value.toString().isEmpty ? message : null,
    };
  }

  static String? notBlank(dynamic value, {String? msg}) {
    final String message = msg ?? FollyMessages.current.stringNotBlank;

    return switch (value) {
      null => message,
      Iterable<dynamic> _ =>
        value.isEmpty ||
                (value.length == 1 &&
                    notBlank(value.first, msg: message) != null)
            ? message
            : null,
      Map<dynamic, dynamic> _ =>
        value.isEmpty ||
                (value.length == 1 &&
                    (notBlank(value.keys.first, msg: message) != null ||
                        notBlank(value.values.first, msg: message) != null))
            ? message
            : null,
      _ => value.toString().trim().isEmpty ? message : null,
    };
  }

  static String? intGTEZero(int? value, {String? msg}) =>
      (value ?? -1) >= 0 ? null : msg ?? FollyMessages.current.valueGteZero;

  static String? intGTZero(int? value, {String? msg}) =>
      (value ?? -1) > 0 ? null : msg ?? FollyMessages.current.valueGtZero;

  static String? intLTZero(int? value, {String? msg}) =>
      (value ?? 1) < 0 ? null : msg ?? FollyMessages.current.valueLtZero;

  static String? intLTEZero(int? value, {String? msg}) =>
      (value ?? 1) <= 0 ? null : msg ?? FollyMessages.current.valueLteZero;

  static String? intNullGTEZero(int? value, {String? msg}) =>
      (value == null || value >= 0)
      ? null
      : msg ?? FollyMessages.current.valueNullOrGteZero;

  static String? intNullGTZero(int? value, {String? msg}) =>
      (value == null || value > 0)
      ? null
      : msg ?? FollyMessages.current.valueNullOrGtZero;

  static String? intNullLTZero(int? value, {String? msg}) =>
      (value == null || value < 0)
      ? null
      : msg ?? FollyMessages.current.valueNullOrLtZero;

  static String? intNullLTEZero(int? value, {String? msg}) =>
      (value == null || value <= 0)
      ? null
      : msg ?? FollyMessages.current.valueNullOrLteZero;
}
