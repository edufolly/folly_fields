import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/duration_validator.dart';

void main() {
  DurationValidator validator = DurationValidator();

  group('DurationValidator parse', () {
    Map<String?, Duration?> domain = <String?, Duration?>{
      null: null,
      '': null,
      ' ': null,
      '-': null,
      'abc': null,
      '1': null,
      'ms': null,
      '1x': null,
      '1h 1x': null,
      '1s 1h': null,
      '1hh': null,
      '1 h': null,
      '0ms': Duration.zero,
      '500ms': const Duration(milliseconds: 500),
      '1s 500ms': const Duration(seconds: 1, milliseconds: 500),
      '1s500ms': const Duration(seconds: 1, milliseconds: 500),
      '1m': const Duration(minutes: 1),
      '1m 1ms': const Duration(minutes: 1, milliseconds: 1),
      '2m 3s': const Duration(minutes: 2, seconds: 3),
      '1h': const Duration(hours: 1),
      '1h 30m': const Duration(hours: 1, minutes: 30),
      '1h30m': const Duration(hours: 1, minutes: 30),
      '  1h   30m  ': const Duration(hours: 1, minutes: 30),
      '1d': const Duration(days: 1),
      '1M': const Duration(days: DurationValidator.daysPerMonth),
      '1y': const Duration(days: DurationValidator.daysPerYear),
      '1y 1M 1d 1h 1m 1s 1ms': const Duration(
        days: 365 + 30 + 1,
        hours: 1,
        minutes: 1,
        seconds: 1,
        milliseconds: 1,
      ),
      '90m': const Duration(minutes: 90),
      '-1h 30m': const Duration(hours: -1, minutes: -30),
      '99999999999999999999999ms': null,
      '10000000000000000000000ms': null,
      // Each part is a valid number, but the duration does not fit in the
      // microseconds of a Duration.
      '1000000000000000000ms': null,
      '106751992d': null,
      '106751991d 5h': null,
      '106751991d': const Duration(days: 106751991),
      '300y': const Duration(days: 300 * DurationValidator.daysPerYear),
      // Fits in 64 bits, but the web would round it.
      '3000y 1ms': kIsWeb
          ? null
          : const Duration(
              days: 3000 * DurationValidator.daysPerYear,
              milliseconds: 1,
            ),
    };

    for (final MapEntry<String?, Duration?>(:String? key, :Duration? value)
        in domain.entries) {
      test(
        "Testing '$key' => $value",
        () => expect(validator.parse(key), value),
      );
    }
  });

  group('DurationValidator format', () {
    Map<Duration?, String?> domain = <Duration?, String?>{
      null: null,
      Duration.zero: '0ms',
      const Duration(milliseconds: 500): '500ms',
      const Duration(seconds: 1, milliseconds: 500): '1s 500ms',
      const Duration(minutes: 1, milliseconds: 1): '1m 1ms',
      const Duration(hours: 1, minutes: 30): '1h 30m',
      const Duration(days: 1): '1d',
      const Duration(days: 29): '29d',
      const Duration(days: 30): '1M',
      const Duration(days: 364): '12M 4d',
      const Duration(days: 365): '1y',
      const Duration(days: 370): '1y 5d',
      const Duration(days: 395): '1y 1M',
      const Duration(hours: -1, minutes: -30): '-1h 30m',
    };

    for (final MapEntry<Duration?, String?>(:Duration? key, :String? value)
        in domain.entries) {
      test(
        'Testing $key => $value',
        () => expect(validator.format(key), value),
      );
    }
  });

  group('DurationValidator round trip', () {
    List<Duration> domain = <Duration>[
      Duration.zero,
      const Duration(milliseconds: 1),
      const Duration(milliseconds: 999),
      const Duration(seconds: 59, milliseconds: 1),
      const Duration(minutes: 59, seconds: 59),
      const Duration(hours: 23, minutes: 59),
      const Duration(days: 29, hours: 23),
      const Duration(days: 30),
      const Duration(days: 359),
      const Duration(days: 360),
      const Duration(days: 364),
      const Duration(days: 365),
      const Duration(days: 370),
      const Duration(days: 395),
      const Duration(days: 730, milliseconds: 1),
      const Duration(milliseconds: -1500),
    ];

    for (final Duration duration in domain) {
      test(
        'Testing $duration',
        () => expect(validator.parse(validator.format(duration)), duration),
      );
    }
  });

  group('DurationValidator valid', () {
    Map<String?, String?> domain = <String?, String?>{
      null: null,
      '': null,
      ' ': null,
      '500ms': null,
      '1s 500ms': null,
      '1x': FollyMessages.current.durationInvalid,
      '1s 1h': FollyMessages.current.durationInvalid,
    };

    for (final MapEntry<String?, String?>(:String? key, :String? value)
        in domain.entries) {
      test("Testing '$key'", () {
        expect(validator.valid(key), value);
        expect(validator.isValid(key), value == null);
      });
    }
  });

  group('DurationValidator custom suffixes', () {
    DurationValidator custom = DurationValidator(
      hourSuffix: ' horas',
      minuteSuffix: 'min',
      secondSuffix: 's.',
    );

    test(
      'parse',
      () => expect(
        custom.parse('2 horas 5min 3s.'),
        const Duration(hours: 2, minutes: 5, seconds: 3),
      ),
    );

    test('dot is escaped', () => expect(custom.parse('3sx'), isNull));

    test(
      'format',
      () => expect(
        custom.format(const Duration(hours: 2, minutes: 5, seconds: 3)),
        '2 horas 5min 3s.',
      ),
    );
  });

  group('DurationValidator Coverage', () {
    test('keyboard', () => expect(validator.keyboard, isNotNull));

    test('strip', () => expect(validator.strip('1h'), '1h'));
  });
}
