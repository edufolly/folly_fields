import 'dart:math';

import 'package:flutter/services.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/mask_text_input_formatter.dart';
import 'package:folly_fields/validators/abstract_validator.dart';

class MacAddressValidator extends AbstractStringValidator {
  static final Map<String, RegExp> _filter = <String, RegExp>{
    '#': RegExp('[a-fA-F0-9]'),
  };
  static final RegExp _format = RegExp(
    '^([A-F0-9]{2})([A-F0-9]{2})([A-F0-9]{2})'
    r'([A-F0-9]{2})([A-F0-9]{2})([A-F0-9]{2})$',
  );
  static final RegExp _invalidChars = RegExp('[^A-F0-9]');

  MacAddressValidator()
    : super(<TextInputFormatter>[
        UppercaseMask(mask: '##:##:##:##:##:##', filter: _filter),
      ]);

  @override
  String? format(String? value) => strip(value)?.replaceAllMapped(
    _format,
    (Match m) => '${m[1]}:${m[2]}:${m[3]}:${m[4]}:${m[5]}:${m[6]}',
  );

  @override
  String? strip(String? value) => value?.replaceAll(_invalidChars, '');

  @override
  String invalidMessage(FollyMessages messages) => messages.macAddressRequired;

  @override
  bool isValid(String? value) {
    String? v = strip(value);
    if (v == null || v.length != 12) return false;
    return format(v)?.length == 17;
  }

  static final Random _random = Random();

  static String generate() => List<String>.generate(
    17,
    (int index) =>
        (index + 1) % 3 == 0 ? ':' : _random.nextInt(16).toRadixString(16),
  ).join().toUpperCase();
}
