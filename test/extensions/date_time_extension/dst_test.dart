import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/extensions/date_time_extension.dart';

/// Checks only the calendar fields, so the tests pass in any time zone. Run
/// them with a DST zone (e.g. `TZ=America/New_York`) to cover 23 and 25 hour
/// days.
void main() {
  // Every day of two years, at midnight and at noon. Most DST zones change
  // their offset in these years.
  List<DateTime> days = <DateTime>[
    for (int day = 0; day < 731; day++) ...<DateTime>[
      DateTime(2023, 1, 1 + day),
      DateTime(2023, 1, 1 + day, 12),
    ],
  ];

  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// [date] plus [days] calendar days.
  DateTime plusDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  group('DateTimeExtension across DST changes', () {
    test('weekFirstDay and weekLastDay', () {
      for (final DateTime day in days) {
        for (
          int weekday = DateTime.monday;
          weekday <= DateTime.sunday;
          weekday++
        ) {
          DateTime first = day.weekFirstDay(weekday);
          int back = (day.weekday - weekday) % 7;
          expect(
            sameDay(first, plusDays(day, -back)),
            isTrue,
            reason: '$day $weekday',
          );
          expect(first.hour, 0, reason: '$day $weekday');

          DateTime last = day.weekLastDay(weekday);
          int forward = (weekday - day.weekday) % 7;
          expect(
            sameDay(last, plusDays(day, forward)),
            isTrue,
            reason: '$day $weekday',
          );
        }
      }
    });

    test('prev and next week', () {
      for (final DateTime day in days) {
        DateTime first = day.weekFirstDay();
        DateTime last = day.weekLastDay();
        expect(
          sameDay(day.prevWeekFirstDay(), plusDays(first, -7)),
          isTrue,
          reason: '$day',
        );
        expect(
          sameDay(day.nextWeekFirstDay(), plusDays(first, 7)),
          isTrue,
          reason: '$day',
        );
        expect(
          sameDay(day.prevWeekLastDay(), plusDays(last, -7)),
          isTrue,
          reason: '$day',
        );
        expect(
          sameDay(day.nextWeekLastDay(), plusDays(last, 7)),
          isTrue,
          reason: '$day',
        );
      }
    });

    test('prev and next month', () {
      for (final DateTime day in days) {
        DateTime prev = DateTime(day.year, day.month - 1);
        DateTime next = DateTime(day.year, day.month + 1);

        DateTime prevFirst = day.prevMonthFirstDay;
        expect(sameDay(prevFirst, prev), isTrue, reason: '$day');
        expect(prevFirst.hour, 0, reason: '$day');

        DateTime prevLast = day.prevMonthLastDay;
        expect(
          sameDay(prevLast, DateTime(day.year, day.month, 0)),
          isTrue,
          reason: '$day',
        );
        expect(prevLast.hour, 23, reason: '$day');

        DateTime nextFirst = day.nextMonthFirstDay;
        expect(sameDay(nextFirst, next), isTrue, reason: '$day');
        expect(nextFirst.hour, 0, reason: '$day');

        DateTime nextLast = day.nextMonthLastDay;
        expect(
          sameDay(nextLast, DateTime(day.year, day.month + 2, 0)),
          isTrue,
          reason: '$day',
        );
        expect(nextLast.hour, 23, reason: '$day');
      }
    });

    test('UTC stays UTC', () {
      DateTime utc = DateTime.utc(2023, 3, 15, 12);
      expect(utc.weekFirstDay().isUtc, isTrue);
      expect(utc.nextWeekFirstDay().isUtc, isTrue);
      expect(utc.prevMonthLastDay.isUtc, isTrue);
      expect(utc.nextMonthFirstDay.isUtc, isTrue);
      expect(utc.nextMonthFirstDay, DateTime.utc(2023, 4));
    });
  });
}
