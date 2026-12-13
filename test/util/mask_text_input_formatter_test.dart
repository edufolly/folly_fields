import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';

const String cpfMask = '###.###.###-##';
const String cnpjMask = '##.###.###/####-##';

/// A value with the cursor at [offset], or at the end.
TextEditingValue _value(String text, [int? offset]) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: offset ?? text.length),
);

/// Types [char] at the cursor of [value].
TextEditingValue _type(TextEditingValue value, String char) {
  int offset = value.selection.baseOffset;
  return _value(
    value.text.substring(0, offset) + char + value.text.substring(offset),
    offset + char.length,
  );
}

/// Deletes the char before the cursor of [value] (backspace).
TextEditingValue _backspace(TextEditingValue value) {
  int offset = value.selection.baseOffset;
  return _value(
    value.text.substring(0, offset - 1) + value.text.substring(offset),
    offset - 1,
  );
}

/// Applies [formatter] to the edit [edit] of [oldValue].
TextEditingValue _edit(
  TextInputFormatter formatter,
  TextEditingValue oldValue,
  TextEditingValue Function(TextEditingValue) edit,
) => formatter.formatEditUpdate(oldValue, edit(oldValue));

/// Types [text] char by char from empty, with the same [formatter].
TextEditingValue _typeAll(TextInputFormatter formatter, String text) {
  TextEditingValue value = TextEditingValue.empty.copyWith(
    selection: const TextSelection.collapsed(offset: 0),
  );
  for (int pos = 0; pos < text.length; pos++) {
    value = _edit(
      formatter,
      value,
      (TextEditingValue v) => _type(v, text[pos]),
    );
  }
  return value;
}

void main() {
  group('MaskTextInputFormatter fresh formatter', () {
    test('backspace on a masked value', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('123.456.789-09'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
      expect(result.selection.baseOffset, 13);
    });

    test('backspace on a raw value', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('12345678909'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
    });

    test('typing one digit at the end', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('123.456.789-0'),
        (TextEditingValue v) => _type(v, '9'),
      );
      expect(result.text, '123.456.789-09');
      expect(result.selection.baseOffset, 14);
    });

    test('typing one digit after a separator', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('123'),
        (TextEditingValue v) => _type(v, '4'),
      );
      expect(result.text, '123.4');
      expect(result.selection.baseOffset, 5);
    });

    test('typing on a full value is ignored', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('123.456.789-09'),
        (TextEditingValue v) => _type(v, '1'),
      );
      expect(result.text, '123.456.789-09');
    });
  });

  group('MaskTextInputFormatter typing from empty', () {
    test('CPF', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);
      TextEditingValue value = _typeAll(formatter, '12345678909');
      expect(value.text, '123.456.789-09');
      expect(value.selection.baseOffset, 14);
      expect(formatter.getUnmaskedText(), '12345678909');
      expect(formatter.isFill(), isTrue);
    });

    test('letters are rejected', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);
      expect(_typeAll(formatter, '12a3').text, '123');
    });

    test('phone with a leading separator', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(
        mask: '(##) ####-####',
      );
      expect(_typeAll(formatter, '1123456789').text, '(11) 2345-6789');
    });
  });

  group('MaskTextInputFormatter deleting in the middle', () {
    test('backspace after the fifth digit', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask),
        _value('123.456.789-09', 6),
        _backspace,
      );
      expect(result.text, '123.467.890-9');
      expect(result.selection.baseOffset, 5);
    });

    test('deleting a selection', () {
      TextEditingValue oldValue = const TextEditingValue(
        text: '123.456.789-09',
        selection: TextSelection(baseOffset: 4, extentOffset: 8),
      );
      TextEditingValue result = MaskTextInputFormatter(mask: cpfMask)
          .formatEditUpdate(oldValue, _value('123.789-09', 4));
      expect(result.text, '123.789.09');
      expect(result.selection.baseOffset, 3);
    });

    test('a fresh formatter edits like the one that typed the value', () {
      List<TextEditingValue> olds = <TextEditingValue>[
        _value('123.456.789-09', 6),
        _value('123.456.789-09', 4),
        _value('123.456.789-09', 14),
        const TextEditingValue(
          text: '123.456.789-09',
          selection: TextSelection(baseOffset: 4, extentOffset: 8),
        ),
      ];

      for (final TextEditingValue oldValue in olds) {
        TextEditingValue newValue = oldValue.selection.isCollapsed
            ? _backspace(oldValue)
            : _value(
                oldValue.text.replaceRange(
                  oldValue.selection.start,
                  oldValue.selection.end,
                  '',
                ),
                oldValue.selection.start,
              );

        MaskTextInputFormatter typed = MaskTextInputFormatter(mask: cpfMask);
        _typeAll(typed, '12345678909');

        expect(
          MaskTextInputFormatter(mask: cpfMask)
              .formatEditUpdate(oldValue, newValue),
          typed.formatEditUpdate(oldValue, newValue),
          reason: '$oldValue',
        );
      }
    });

    test('same formatter after typing', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);
      TextEditingValue value = _typeAll(formatter, '12345678909');
      TextEditingValue result = _edit(
        formatter,
        value.copyWith(selection: const TextSelection.collapsed(offset: 6)),
        _backspace,
      );
      expect(result.text, '123.467.890-9');
    });
  });

  group('MaskTextInputFormatter text changed outside the formatter', () {
    test('text set after typing', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);
      _typeAll(formatter, '111');
      TextEditingValue result = _edit(
        formatter,
        _value('123.456.789-09'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
    });

    test('text cleared after typing', () {
      MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);
      _typeAll(formatter, '12345');
      TextEditingValue result = _edit(
        formatter,
        _value(''),
        (TextEditingValue v) => _type(v, '9'),
      );
      expect(result.text, '9');
    });

    test('initialText differs from the field text', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(mask: cpfMask, initialText: '999'),
        _value('123.456.789-09'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
    });
  });

  group('UppercaseMask', () {
    UppercaseMask plate() => UppercaseMask(
      mask: 'AAA-9#99',
      filter: <String, RegExp>{
        'A': RegExp('[a-zA-Z]'),
        '9': RegExp('[0-9]'),
        '#': RegExp('[a-zA-Z0-9]'),
      },
    );

    test(
      'typing lowercase',
      () => expect(_typeAll(plate(), 'abc1d23').text, 'ABC-1D23'),
    );

    test('backspace with a fresh formatter', () {
      TextEditingValue result = _edit(plate(), _value('ABC-1D23'), _backspace);
      expect(result.text, 'ABC-1D2');
    });
  });

  group('ChangeMask CPF and CNPJ', () {
    ChangeMask cpfCnpj() =>
        ChangeMask(firstMask: cpfMask, secondMask: cnpjMask);

    test(
      'typing a CPF',
      () => expect(_typeAll(cpfCnpj(), '12345678909').text, '123.456.789-09'),
    );

    test(
      'typing a CNPJ',
      () => expect(
        _typeAll(cpfCnpj(), '11222333000181').text,
        '11.222.333/0001-81',
      ),
    );

    test('typing the twelfth digit switches to CNPJ', () {
      ChangeMask formatter = cpfCnpj();
      TextEditingValue value = _typeAll(formatter, '12345678909');
      TextEditingValue result = _edit(
        formatter,
        value,
        (TextEditingValue v) => _type(v, '1'),
      );
      expect(result.text, '12.345.678/9091');
      expect(formatter.getMask(), cnpjMask);
    });

    test('backspace on a CNPJ switches back to CPF', () {
      ChangeMask formatter = cpfCnpj();
      TextEditingValue value = _typeAll(formatter, '123456789091');
      expect(value.text, '12.345.678/9091');
      TextEditingValue result = _edit(formatter, value, _backspace);
      expect(result.text, '123.456.789-09');
      expect(formatter.getMask(), cpfMask);
    });

    test('fresh formatter, typing the twelfth digit', () {
      TextEditingValue result = _edit(
        cpfCnpj(),
        _value('123.456.789-09'),
        (TextEditingValue v) => _type(v, '1'),
      );
      expect(result.text, '12.345.678/9091');
    });

    test('fresh formatter, backspace on a short CNPJ', () {
      TextEditingValue result = _edit(
        cpfCnpj(),
        _value('12.345.678/9091'),
        _backspace,
      );
      expect(result.text, '123.456.789-09');
    });

    test('fresh formatter, backspace on a full CNPJ', () {
      ChangeMask formatter = cpfCnpj();
      TextEditingValue result = _edit(
        formatter,
        _value('11.222.333/0001-81'),
        _backspace,
      );
      expect(result.text, '11.222.333/0001-8');
      expect(formatter.getMask(), cnpjMask);
    });

    test('fresh formatter, backspace on a raw CNPJ', () {
      ChangeMask formatter = cpfCnpj();
      TextEditingValue result = _edit(
        formatter,
        _value('11222333000181'),
        _backspace,
      );
      expect(result.text, '11.222.333/0001-8');
      expect(result.selection.baseOffset, 17);
      expect(formatter.getMask(), cnpjMask);
    });

    test('fresh formatter, typing on a raw 13 digit value', () {
      TextEditingValue result = _edit(
        cpfCnpj(),
        _value('1122233300018'),
        (TextEditingValue v) => _type(v, '1'),
      );
      expect(result.text, '11.222.333/0001-81');
    });

    test('fresh formatter, backspace on a raw CPF', () {
      ChangeMask formatter = cpfCnpj();
      TextEditingValue result = _edit(
        formatter,
        _value('12345678909'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
      expect(formatter.getMask(), cpfMask);
    });

    test('fresh formatter, raw CPF growing to a CNPJ', () {
      TextEditingValue result = _edit(
        cpfCnpj(),
        _value('12345678909'),
        (TextEditingValue v) => _type(v, '1'),
      );
      expect(result.text, '12.345.678/9091');
    });

    test('fresh formatter, backspace on a CPF', () {
      TextEditingValue result = _edit(
        cpfCnpj(),
        _value('123.456.789-09'),
        _backspace,
      );
      expect(result.text, '123.456.789-0');
    });
  });

  group('ChangeMask phone', () {
    ChangeMask phone() =>
        ChangeMask(firstMask: '(##) ####-####', secondMask: '(##) #####-####');

    test(
      'typing a mobile phone',
      () => expect(_typeAll(phone(), '11987654321').text, '(11) 98765-4321'),
    );

    test('fresh formatter, backspace on a mobile phone', () {
      TextEditingValue result = _edit(
        phone(),
        _value('(11) 98765-4321'),
        _backspace,
      );
      expect(result.text, '(11) 9876-5432');
    });

    test('fresh formatter, backspace on a landline', () {
      TextEditingValue result = _edit(
        phone(),
        _value('(11) 2345-6789'),
        _backspace,
      );
      expect(result.text, '(11) 2345-678');
    });
  });

  group('MaskTextInputFormatter helpers', () {
    MaskTextInputFormatter formatter = MaskTextInputFormatter(mask: cpfMask);

    test(
      'maskText',
      () => expect(formatter.maskText('12345678909'), '123.456.789-09'),
    );

    test(
      'unmaskText',
      () => expect(formatter.unmaskText('123.456.789-09'), '12345678909'),
    );

    test('empty mask', () {
      TextEditingValue result = _edit(
        MaskTextInputFormatter(),
        _value('abc'),
        _backspace,
      );
      expect(result.text, 'ab');
    });
  });
}
