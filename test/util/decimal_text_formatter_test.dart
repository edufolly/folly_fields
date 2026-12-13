import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/decimal_text_formatter.dart';

/// Formats [text] pasted into an empty field.
String _paste(DecimalTextFormatter formatter, String text) => formatter
    .formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    )
    .text;

void main() {
  group('DecimalTextFormatter default separators', () {
    Map<String, String> domain = <String, String>{
      '': '0,00',
      '1': '1,00',
      '12': '0,12',
      '123': '1,23',
      '123456': '1.234,56',
      '123456789': '1.234.567,89',
    };

    for (final MapEntry<String, String>(:String key, :String value)
        in domain.entries) {
      test(
        'Typing $key',
        () => expect(_paste(DecimalTextFormatter(precision: 2), key), value),
      );
    }

    test('keeps every digit of a large integer part', () {
      expect(
        _paste(DecimalTextFormatter(precision: 2), '12345678901234567890123'),
        '123.456.789.012.345.678.901,23',
      );
    });

    test('letters are rejected', () {
      DecimalTextFormatter formatter = DecimalTextFormatter(precision: 2);
      TextEditingValue oldValue = const TextEditingValue(
        text: '1,23',
        selection: TextSelection.collapsed(offset: 4),
      );
      TextEditingValue result = formatter.formatEditUpdate(
        oldValue,
        const TextEditingValue(
          text: '1,23a',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(result, oldValue);
    });
  });

  group('DecimalTextFormatter regex special separators', () {
    Set<(String, String)> domain = <(String, String)>{
      ('.', ','),
      (']', r'\'),
      ('^', '['),
      ('|', '*'),
      (r'$', ' '),
    };

    for (final (String decimal, String thousand) in domain) {
      test("decimal '$decimal' and thousand '$thousand'", () {
        DecimalTextFormatter formatter = DecimalTextFormatter(
          precision: 2,
          decimalSeparator: decimal,
          thousandSeparator: thousand,
        );

        expect(formatter.allow.hasMatch('a'), isFalse);
        expect(
          _paste(formatter, '123456789'),
          '1${thousand}234${thousand}567${decimal}89',
        );
      });
    }

    test('precision zero', () {
      DecimalTextFormatter formatter = DecimalTextFormatter(
        precision: 0,
        thousandSeparator: ']',
      );
      expect(formatter.allow.hasMatch(','), isFalse);
      expect(_paste(formatter, '1234567'), '1]234]567');
    });
  });
}
