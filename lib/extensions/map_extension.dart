extension NullableMapExtension<K, V> on Map<K, V>? {
  /// Whether this is null or has no entries.
  bool get isNullOrEmpty => this?.isEmpty ?? true;

  /// Whether this is not null and has entries.
  bool get isNotNullOrEmpty => this?.isNotEmpty ?? false;
}
