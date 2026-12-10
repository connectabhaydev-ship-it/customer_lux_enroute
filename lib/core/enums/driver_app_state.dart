import '../utils/enum_utils.dart';

/// Whether the driver app was open or in the background when it sent a
/// location fix (`appState`). Background explains longer gaps.
enum DriverAppState {
  foreground,
  background;

  /// The API value, or null when unknown.
  static DriverAppState? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
