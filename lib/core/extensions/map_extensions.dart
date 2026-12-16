extension MapX on Map<String, dynamic> {
  /// Drops null, blank-string, empty-list and empty-map values.
  /// Use on request bodies so optional fields are not sent.
  Map<String, dynamic> removeNullOrEmpty() {
    final result = <String, dynamic>{};
    forEach((key, value) {
      final isEmpty =
          value == null ||
          (value is String && value.trim().isEmpty) ||
          (value is Iterable && value.isEmpty) ||
          (value is Map && value.isEmpty);
      if (!isEmpty) result[key] = value;
    });
    return result;
  }
}
