import '../localization/l10n/app_localizations.dart';

/// The permissions the app asks for: location (pickup) and notifications
/// (ride updates).
enum AppPermission { location, notifications }

/// The wording of every dialog that asks for one, so it reads the same
/// wherever it is asked.
extension AppPermissionX on AppPermission {
  String title(AppLocalizations l10n) => switch (this) {
    AppPermission.location => l10n.kTurnOnLocation,
    AppPermission.notifications => l10n.kTurnOnNotifications,
  };

  /// What the customer gets from it, before the system prompt.
  String message(AppLocalizations l10n) => switch (this) {
    AppPermission.location => l10n.kLocationRationaleMessage,
    AppPermission.notifications => l10n.kNotificationRationaleMessage,
  };

  /// It is off and only the settings can turn it on.
  String settingsMessage(AppLocalizations l10n) => switch (this) {
    AppPermission.location => l10n.kLocationPermissionMessage,
    AppPermission.notifications => l10n.kNotificationPermissionMessage,
  };
}
