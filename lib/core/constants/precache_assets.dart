import 'package:meta/meta.dart';

import '../../generated/assets.gen.dart';

/// Large images and first-screen SVGs precached at app start
/// (`bootstrap.dart`), so they show on first frame without a pop-in. Rule:
/// "Precache large images and SVGs" in `docs/project/rules.md`.
@immutable
abstract final class PrecacheAssets {
  const PrecacheAssets._();

  static final List<String> paths = [
    // Splash screen logo
    Assets.icLauncher.launcherIcon.path,
    // Welcome + auth screens
    Assets.images.authFormLogo.path,
    Assets.svgs.welcomeIntro.path,
    Assets.svgs.email.path,
    Assets.svgs.apple.path,
    Assets.svgs.google.path,
    // Dashboard bottom nav
    Assets.svgs.home.path,
    Assets.svgs.clock.path,
    Assets.svgs.profile.path,
    // Home tab
    Assets.svgs.bell.path,
    Assets.svgs.locationPin.path,
    // Blocking loading overlay
    Assets.images.appLogo.path,
    // Empty states (trip history, payment) and the choose location artwork
    Assets.images.noHistory.path,
    Assets.images.noSavedCards.path,
    Assets.images.selectLocation.path,
    // Signed-out-elsewhere dialog (shown without warning on a 401)
    Assets.images.accountLoggedOut.path,
  ];
}
