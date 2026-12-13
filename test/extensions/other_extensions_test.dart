import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/extensions/iterable_enum_extension.dart';
import 'package:folly_fields/extensions/list_extension.dart' as list;
import 'package:folly_fields/extensions/map_extension.dart' as map;
import 'package:folly_fields/extensions/scope_extension.dart' as scope;

enum _Fruit { apple, banana }

void main() {
  group('ScopeExtension', () {
    test('let, also, takeIf and takeUnless', () {
      expect(2.let((int it) => it * 3), 6);

      int seen = 0;
      expect(5.also((int it) => seen = it), 5);
      expect(seen, 5);

      expect(4.takeIf((int it) => it.isEven), 4);
      expect(3.takeIf((int it) => it.isEven), isNull);
      expect(3.takeUnless((int it) => it.isEven), 3);
      expect(4.takeUnless((int it) => it.isEven), isNull);
    });

    test('helpers', () {
      expect(() => scope.todo('later'), throwsUnimplementedError);
      expect(() => scope.error('boom'), throwsException);
      expect(scope.parseString(12), '12');
      expect(scope.isNull(null), isTrue);
      expect(scope.isNull(0), isFalse);
      expect(scope.isNotNull(0), isTrue);
      expect(scope.isNotNull(null), isFalse);
    });
  });

  group('IterableEnumExtension', () {
    test('finds by name or falls back', () {
      expect(_Fruit.values.byNameOrNull('banana'), _Fruit.banana);
      expect(_Fruit.values.byNameOrNull('pear'), isNull);
      expect(_Fruit.values.byNameOrNull(null), isNull);
      expect(
        _Fruit.values.byNameOrDefault('pear', defaultValue: _Fruit.apple),
        _Fruit.apple,
      );
      expect(
        _Fruit.values.byNameOrDefault('banana', defaultValue: _Fruit.apple),
        _Fruit.banana,
      );
    });
  });

  group('List and map helpers', () {
    test('isNullOrEmpty and isNotEmpty', () {
      const List<int>? none = null;

      expect(none.isNullOrEmpty, isTrue);
      expect(<int>[].isNullOrEmpty, isTrue);
      expect(<int>[1].isNullOrEmpty, isFalse);

      expect(list.isNullOrEmpty(null), isTrue);
      expect(list.isNullOrEmpty(<int>{}), isTrue);
      expect(list.isNotEmpty(<int>[1]), isTrue);
      expect(list.isNotEmpty(null), isFalse);

      expect(map.isNullOrEmpty(null), isTrue);
      expect(map.isNullOrEmpty(<int, int>{}), isTrue);
      expect(map.isNotEmpty(<int, int>{1: 1}), isTrue);
      expect(map.isNotEmpty(null), isFalse);
    });

    test('intersperse', () {
      expect(<int>[1, 2, 3].intersperse(0), <int>[1, 0, 2, 0, 3]);
      expect(<int>[1].intersperse(0), <int>[1]);
      expect(<int>[].intersperse(0), isEmpty);
    });
  });
}
