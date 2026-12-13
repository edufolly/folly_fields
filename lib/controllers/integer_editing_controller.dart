import 'package:flutter/widgets.dart';
import 'package:folly_fields/src/int_parser.dart';
import 'package:folly_fields/src/scope_extension.dart';

class IntegerEditingController extends TextEditingController {
  IntegerEditingController({int? value})
    : super(text: value?.let(parseString) ?? '');

  int? get integer => tryParseInt(text);

  set integer(int? value) => text = value?.let(parseString) ?? '';
}
