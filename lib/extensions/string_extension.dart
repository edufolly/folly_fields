import 'dart:math' as math;

extension NullableStringExtension on String? {
  bool get isNullOrEmpty => this?.isEmpty ?? true;

  bool get isBlank => this?.trim().isEmpty ?? false;

  bool get isNullOrBlank => this?.trim().isEmpty ?? true;
}

bool isNullOrEmpty(String? it) => it.isNullOrEmpty;

bool isBlank(String? it) => it.isBlank;

bool isNullOrBlank(String? it) => it.isNullOrBlank;

extension StringExtension on String {
  static final RegExp _nonAlphanumericSpace = RegExp(r'[^a-zA-Z0-9\s]');
  static final RegExp _nonAlphanumeric = RegExp('[^a-zA-Z0-9]');
  static final RegExp _nonSnake = RegExp('[^_a-z0-9]');
  static final RegExp _startsWithDigit = RegExp('[0-9]');
  static final RegExp _upperLetter = RegExp('[A-Z]');
  static final RegExp _underscores = RegExp('_+');

  String take(int length) => substring(0, math.min(this.length, length));

  String repeat(int length) =>
      List<String>.generate(length, (_) => this).join();

  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  String get capitalizeWords =>
      split(' ').map((String e) => e.capitalize).join(' ');

  // TODO(edufolly): Add more characters.
  String get normalize => splitMapJoin(
    _nonAlphanumericSpace,
    onMatch: (Match e) {
      return switch (e.group(0)) {
        'á' || 'à' || 'ã' || 'â' || 'ä' || 'å' => 'a',
        'Á' || 'À' || 'Ã' || 'Â' || 'Ä' || 'Å' => 'A',
        'ç' => 'c',
        'Ç' => 'C',
        'é' || 'è' || 'ê' || 'ë' => 'e',
        'É' || 'È' || 'Ê' || 'Ë' => 'E',
        'í' || 'ì' || 'î' || 'ï' => 'i',
        'Í' || 'Ì' || 'Î' || 'Ï' => 'I',
        'ó' || 'ò' || 'õ' || 'ô' || 'ö' => 'o',
        'Ó' || 'Ò' || 'Õ' || 'Ô' || 'Ö' => 'O',
        'ú' || 'ù' || 'û' || 'ü' => 'u',
        'Ú' || 'Ù' || 'Û' || 'Ü' => 'U',
        _ => e.group(0) ?? '',
      };
    },
    onNonMatch: (String e) => e,
  );

  bool get isPascalCase =>
      !(isEmpty ||
          contains(_nonAlphanumeric) ||
          startsWith(_startsWithDigit)) &&
      this[0].toUpperCase() == this[0];

  bool get isCamelCase =>
      !(isEmpty ||
          contains(_nonAlphanumeric) ||
          startsWith(_startsWithDigit)) &&
      this[0].toLowerCase() == this[0];

  bool get isSnakeCase =>
      !(isEmpty || contains(_nonSnake) || startsWith(_startsWithDigit));

  String get _camel2Snake => splitMapJoin(
    _upperLetter,
    onMatch: (Match m) => '_${m.group(0)!.toLowerCase()}',
    onNonMatch: (String n) => n,
  );

  String get _snake2Pascal => toLowerCase().splitMapJoin(
    _underscores,
    onMatch: (Match m) => '',
    onNonMatch: (String n) =>
        n.isEmpty ? n : n[0].toUpperCase() + n.substring(1),
  );

  String get _pascal2Camel =>
      isEmpty ? this : this[0].toLowerCase() + substring(1);

  String get camel2Snake =>
      isCamelCase ? _camel2Snake : throw Exception('Invalid camel case: $this');

  String get pascal2Camel => isPascalCase
      ? _pascal2Camel
      : throw Exception('Invalid pascal case: $this');

  String get camel2Pascal => isCamelCase
      ? this[0].toUpperCase() + substring(1)
      : throw Exception('Invalid camel case: $this');

  String get snake2Pascal => isSnakeCase
      ? _snake2Pascal
      : throw Exception('Invalid snake case: $this');

  String get snake2Camel => isSnakeCase
      ? _snake2Pascal._pascal2Camel
      : throw Exception('Invalid snake case: $this');

  String get pascal2Snake => isPascalCase
      ? _camel2Snake.substring(1)
      : throw Exception('Invalid pascal case: $this');

  String get splitCase => splitMapJoin(
    _upperLetter,
    onMatch: (Match m) => ' ${m.group(0)}',
    onNonMatch: (String s) => s,
  );
}
