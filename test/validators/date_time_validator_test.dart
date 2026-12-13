import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/validators/date_time_validator.dart';

void main() {
  group('DateTimeValidator parse', () {
    DateTimeValidator validator = DateTimeValidator();

    Map<String?, DateTime?> domain = <String?, DateTime?>{
      null: null,
      '': null,
      '01/01/2000': null,
      '01/01/2000 00:00': DateTime(2000),
      '31/12/2000 23:59': DateTime(2000, 12, 31, 23, 59),
      '29/02/2000 12:30': DateTime(2000, 2, 29, 12, 30),
      '29/02/2001 12:30': null,
      '32/01/2000 00:00': null,
      '01/13/2000 00:00': null,
      '01/01/00 00:00': null,
      '01/01/2000 24:00': null,
      '01/01/2000 23:60': null,
      '01/01/2000 0:00': null,
      '01/01/2000 00:00:00': null,
    };

    for (final MapEntry<String?, DateTime?>(:String? key, :DateTime? value)
        in domain.entries) {
      test("Testing '$key'", () {
        expect(validator.parse(key), value);
        expect(validator.isValid(key), value != null);
      });
    }
  });

  group('DateTimeValidator valid messages', () {
    DateTimeValidator validator = DateTimeValidator();
    FollyMessages m = FollyMessages.current;

    Map<String?, String?> domain = <String?, String?>{
      null: m.dateTimeInvalid,
      '': m.dateTimeInvalid,
      '01/01/2000 10:00': null,
      '01/01/2000': m.dateTimePartsInvalid,
      '32/01/2000 10:00': m.dayInvalid,
      '01/13/2000 10:00': m.monthInvalid,
      '01/01/2000 24:00': m.hourInvalid,
      '01/01/2000 10:60': m.minuteInvalid,
    };

    for (final MapEntry<String?, String?>(:String? key, :String? value)
        in domain.entries) {
      test("Testing '$key'", () => expect(validator.valid(key), value));
    }
  });

  group('DateTimeValidator format', () {
    DateTimeValidator validator = DateTimeValidator();

    test('null', () => expect(validator.format(null), isNull));

    test(
      'date',
      () => expect(
        validator.format(DateTime(2000, 12, 31, 23, 59)),
        '31/12/2000 23:59',
      ),
    );

    test('round trip', () {
      DateTime date = DateTime(2024, 2, 29, 7, 5);
      expect(validator.parse(validator.format(date)), date);
    });
  });

  group('DateTimeValidator custom format', () {
    DateTimeValidator validator = DateTimeValidator(
      dateFormat: 'yyyy-MM-dd HH:mm',
      mask: '####-##-## ##:##',
    );

    test(
      'parse',
      () => expect(
        validator.parse('2000-12-31 23:59'),
        DateTime(2000, 12, 31, 23, 59),
      ),
    );

    test(
      'default format is rejected',
      () => expect(validator.parse('31/12/2000 23:59'), isNull),
    );

    test(
      'valid',
      () => expect(
        validator.valid('2000-02-30 10:00'),
        FollyMessages.current.dateTimeInvalid,
      ),
    );

    test(
      'format',
      () => expect(
        validator.format(DateTime(2000, 12, 31, 23, 59)),
        '2000-12-31 23:59',
      ),
    );
  });

  group('DateTimeValidator Coverage', () {
    DateTimeValidator validator = DateTimeValidator();

    test(
      'strip',
      () => expect(validator.strip('01/01/2000 00:00'), '01/01/2000 00:00'),
    );

    test('keyboard', () => expect(validator.keyboard, isNotNull));
  });
}
