import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/extensions/string_extension.dart';

void main() {
  group('StringExtension capitalize edge cases', () {
    Set<(String, String)> domain = <(String, String)>{
      ('', ''),
      ('a', 'A'),
      ('A', 'A'),
      (' ', ' '),
      (' a', ' a'),
      ('a ', 'A '),
      ('é', 'É'),
      ('élan', 'Élan'),
      ('ÉLAN', 'Élan'),
      ('ção', 'Ção'),
      ('ÁGUA VIVA', 'Água viva'),
      ('1abc', '1abc'),
    };

    for (final (String key, String value) in domain) {
      test("Testing '$key' => '$value'", () => expect(key.capitalize, value));
    }
  });

  group('StringExtension capitalizeWords edge cases', () {
    Set<(String, String)> domain = <(String, String)>{
      ('', ''),
      (' ', ' '),
      ('  ', '  '),
      ('a', 'A'),
      ('a b', 'A B'),
      ('a  b', 'A  B'),
      (' a', ' A'),
      ('a ', 'A '),
      (' a b ', ' A B '),
      ('word  last', 'Word  Last'),
      ('élan ção', 'Élan Ção'),
      ('ÁGUA  VIVA', 'Água  Viva'),
    };

    for (final (String key, String value) in domain) {
      test(
        "Testing '$key' => '$value'",
        () => expect(key.capitalizeWords, value),
      );
    }
  });

  group('StringExtension snake_case edge cases', () {
    Set<(String, String, String)> domain = <(String, String, String)>{
      // (snake_case, PascalCase, camelCase)
      ('a', 'A', 'a'),
      ('a_b', 'AB', 'aB'),
      ('a__b', 'AB', 'aB'),
      ('_a', 'A', 'a'),
      ('a_', 'A', 'a'),
      ('_a_', 'A', 'a'),
      ('__a__b__', 'AB', 'aB'),
      ('feature__model', 'FeatureModel', 'featureModel'),
      ('_', '', ''),
      ('__', '', ''),
    };

    for (final (String snake, String pascal, String camel) in domain) {
      test("'$snake' is snake_case", () => expect(snake.isSnakeCase, isTrue));

      test(
        "'$snake'.snake2Pascal => '$pascal'",
        () => expect(snake.snake2Pascal, pascal),
      );

      test(
        "'$snake'.snake2Camel => '$camel'",
        () => expect(snake.snake2Camel, camel),
      );
    }
  });

  group('StringExtension single letter conversions', () {
    test("'a'.camel2Pascal", () => expect('a'.camel2Pascal, 'A'));
    test("'a'.camel2Snake", () => expect('a'.camel2Snake, 'a'));
    test("'A'.pascal2Camel", () => expect('A'.pascal2Camel, 'a'));
    test("'A'.pascal2Snake", () => expect('A'.pascal2Snake, 'a'));
    test("'aB'.camel2Snake", () => expect('aB'.camel2Snake, 'a_b'));
    test("'AB'.pascal2Snake", () => expect('AB'.pascal2Snake, 'a_b'));
  });

  group('StringExtension accents are not cases', () {
    Set<String> domain = <String>{'é', 'élan', 'Élan', 'ação', 'a_ç'};

    for (final String value in domain) {
      test("'$value' is not a case", () {
        expect(value.isCamelCase, isFalse);
        expect(value.isPascalCase, isFalse);
        expect(value.isSnakeCase, isFalse);
        expect(() => value.snake2Pascal, throwsException);
      });
    }
  });

  group('StringExtension normalize edge cases', () {
    Set<(String, String)> domain = <(String, String)>{
      ('', ''),
      ('ação', 'acao'),
      ('ÉLAN', 'ELAN'),
      ('a  b', 'a  b'),
      ('a_b-c', 'a_b-c'),
    };

    for (final (String key, String value) in domain) {
      test("Testing '$key' => '$value'", () => expect(key.normalize, value));
    }
  });

  group('StringExtension take edge cases', () {
    Set<(String, int, String)> domain = <(String, int, String)>{
      ('', 0, ''),
      ('', 3, ''),
      ('abc', 0, ''),
      ('abc', 2, 'ab'),
      ('abc', 3, 'abc'),
      ('abc', 10, 'abc'),
    };

    for (final (String value, int length, String expected) in domain) {
      test(
        "'$value'.take($length) => '$expected'",
        () => expect(value.take(length), expected),
      );
    }
  });
}
