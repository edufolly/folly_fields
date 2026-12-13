extension NullableListExtension<T> on List<T>? {
  bool get isNullOrEmpty => this?.isEmpty ?? true;
}

bool isNullOrEmpty(Iterable<dynamic>? it) => it?.isEmpty ?? true;

bool isNotEmpty(Iterable<dynamic>? it) => it?.isNotEmpty ?? false;

extension ListExtension<T> on List<T> {
  /// A new list with [item] between every two elements.
  List<T> intersperse(T item) =>
      isEmpty ? <T>[] : (expand((T e) => <T>[e, item]).toList()..removeLast());
}
