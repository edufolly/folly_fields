extension NullableIterableExtension<T> on Iterable<T>? {
  /// Whether this is null or has no elements.
  bool get isNullOrEmpty => this?.isEmpty ?? true;

  /// Whether this is not null and has elements.
  bool get isNotNullOrEmpty => this?.isNotEmpty ?? false;
}

extension ListExtension<T> on List<T> {
  /// A new list with [item] between every two elements.
  List<T> intersperse(T item) =>
      isEmpty ? <T>[] : (expand((T e) => <T>[e, item]).toList()..removeLast());
}
