import 'package:folly_fields/src/int_parser.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class DurationValidator extends AbstractValidator<Duration> {
  final String yearSuffix;
  final String monthSuffix;
  final String daySuffix;
  final String hourSuffix;
  final String minuteSuffix;
  final String secondSuffix;
  final String millisecondSuffix;

  DurationValidator({
    this.yearSuffix = 'y',
    this.monthSuffix = 'M',
    this.daySuffix = 'd',
    this.hourSuffix = 'h',
    this.minuteSuffix = 'm',
    this.secondSuffix = 's',
    this.millisecondSuffix = 'ms',
  }) : assert(yearSuffix.isNotEmpty, "yearSuffix can't be empty."),
       assert(monthSuffix.isNotEmpty, "monthSuffix can't be empty."),
       assert(daySuffix.isNotEmpty, "daySuffix can't be empty."),
       assert(hourSuffix.isNotEmpty, "hourSuffix can't be empty."),
       assert(minuteSuffix.isNotEmpty, "minuteSuffix can't be empty."),
       assert(secondSuffix.isNotEmpty, "secondsSuffix can't be empty."),
       assert(
         millisecondSuffix.isNotEmpty,
         "millisecondSuffix can't be empty.",
       );

  /// Days in a year, used by both [format] and [parse].
  static const int daysPerYear = 365;

  /// Days in a month, used by both [format] and [parse].
  static const int daysPerMonth = 30;

  /// In the order of the [regExp] groups.
  static const List<int> _microsecondsPerUnit = <int>[
    daysPerYear * Duration.microsecondsPerDay,
    daysPerMonth * Duration.microsecondsPerDay,
    Duration.microsecondsPerDay,
    Duration.microsecondsPerHour,
    Duration.microsecondsPerMinute,
    Duration.microsecondsPerSecond,
    Duration.microsecondsPerMillisecond,
  ];

  @override
  String? format(Duration? duration) {
    if (duration == null) return null;

    int milliseconds = duration.inMilliseconds;

    if (milliseconds == 0) return '0$millisecondSuffix';

    if (milliseconds < 0) return '-${format(-duration)}';

    int seconds = milliseconds ~/ 1000;
    milliseconds %= 1000;

    int minutes = seconds ~/ 60;
    seconds %= 60;

    int hours = minutes ~/ 60;
    minutes %= 60;

    int days = hours ~/ 24;
    hours %= 24;

    int years = days ~/ daysPerYear;
    days %= daysPerYear;

    int months = days ~/ daysPerMonth;
    days %= daysPerMonth;

    return <(int, String)>[
          (years, yearSuffix),
          (months, monthSuffix),
          (days, daySuffix),
          (hours, hourSuffix),
          (minutes, minuteSuffix),
          (seconds, secondSuffix),
          (milliseconds, millisecondSuffix),
        ]
        .where(((int, String) it) => it.$1 != 0)
        .map(((int, String) it) => '${it.$1}${it.$2}')
        .join(' ');
  }

  @override
  String? strip(String? value) => value;

  /// Matches the whole text. Each unit is optional, in the order year, month,
  /// day, hour, minute, second and millisecond, and its number is a group.
  ///
  /// A suffix must not be followed by a letter, so the minute suffix `m`
  /// never matches the start of the millisecond suffix `ms`.
  late final RegExp regExp = RegExp(
    '^${_suffixes.map(_unitPattern).join(r'\s*')}\$',
    unicode: true,
  );

  List<String> get _suffixes => <String>[
    yearSuffix,
    monthSuffix,
    daySuffix,
    hourSuffix,
    minuteSuffix,
    secondSuffix,
    millisecondSuffix,
  ];

  static String _unitPattern(String suffix) =>
      '(?:(\\d+)${RegExp.escape(suffix)}(?!\\p{L}))?';

  @override
  Duration? parse(String? value) {
    String? text = value?.trim();

    if (text == null || text.isEmpty) return null;

    bool negative = text.startsWith('-');

    if (negative) text = text.substring(1).trim();

    // Every unit is optional, so the empty text would match.
    if (text.isEmpty) return null;

    RegExpMatch? match = regExp.firstMatch(text);

    if (match == null) return null;

    // BigInt because the sum can overflow an int, or be rounded on the web.
    BigInt total = BigInt.zero;

    for (int group = 1; group <= match.groupCount; group++) {
      total +=
          BigInt.parse(match.group(group) ?? '0') *
          BigInt.from(_microsecondsPerUnit[group - 1]);
    }

    int? microseconds = tryToInt(total);

    if (microseconds == null) return null;

    Duration duration = Duration(microseconds: microseconds);

    return negative ? -duration : duration;
  }

  @override
  String? valid(String? value) =>
      value == null || value.trim().isEmpty || parse(value) != null
      ? null
      : FollyMessages.current.durationInvalid;
}
