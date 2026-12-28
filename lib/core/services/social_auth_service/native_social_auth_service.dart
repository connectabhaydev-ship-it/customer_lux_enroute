import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../config/env/environment_config.dart';
import '../../enums/enums.dart';
import '../../localization/app_l10n.dart';
import '../../network/network.dart';
import '../../utils/jwt_utils.dart';
import '../logger_service/logger_service.dart';
import 'base_social_auth_service.dart';
import 'social_account.dart';

/// [BaseSocialAuthService] on the native SDKs: `google_sign_in` (Credential
/// Manager on Android, Google Sign-In on iOS) and `sign_in_with_apple`
/// (native sheet on iOS, web flow through the backend on Android).
class NativeSocialAuthService implements BaseSocialAuthService {
  NativeSocialAuthService([EnvironmentConfig? env])
    : _env = env ?? EnvironmentConfig.instance;

  final EnvironmentConfig _env;

  static const String _tag = 'SocialAuth';

  /// `GoogleSignIn.initialize` may run only once; reset when it fails.
  Future<void>? _googleInit;

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool isConfigured(SocialProvider provider) => switch (provider) {
    // Android needs the web (server) client ID; iOS its own client ID.
    SocialProvider.google =>
      _isIos
          ? _env.googleIosClientId.isNotEmpty
          : _env.googleServerClientId.isNotEmpty,
    // iOS uses the native sheet; Android the web flow (Services ID + callback).
    SocialProvider.apple =>
      _isIos ||
          (_env.appleServiceId.isNotEmpty && _env.appleRedirectUri.isNotEmpty),
  };

  @override
  Future<SocialAccount?> signIn(SocialProvider provider) async {
    if (!isConfigured(provider)) {
      AppLogger.warning(
        '${provider.name} sign-in is not configured',
        tag: _tag,
      );
      throw AppExceptions(appL10n.kSocialSignInUnavailable);
    }
    return switch (provider) {
      SocialProvider.google => _google(),
      SocialProvider.apple => _apple(),
    };
  }

  Future<void> _initGoogle() async {
    final init = _googleInit ??= GoogleSignIn.instance.initialize(
      clientId: _isIos ? _env.googleIosClientId : null,
      serverClientId: _env.googleServerClientId.isEmpty
          ? null
          : _env.googleServerClientId,
    );
    try {
      await init;
    } on Object {
      _googleInit = null;
      rethrow;
    }
  }

  Future<SocialAccount?> _google() async {
    try {
      await _initGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      return SocialAccount(
        provider: SocialProvider.google,
        id: account.id,
        email: account.email,
        name: account.displayName,
        photoUrl: account.photoUrl,
        idToken: account.authentication.idToken,
      );
    } on GoogleSignInException catch (e, st) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      AppLogger.error(
        'Google sign-in failed: ${e.code}',
        tag: _tag,
        error: e,
        stackTrace: st,
      );
      throw AppExceptions(appL10n.kSocialSignInFailed);
    }
  }

  Future<SocialAccount?> _apple() async {
    try {
      if (!await SignInWithApple.isAvailable()) {
        throw AppExceptions(appL10n.kSocialSignInUnavailable);
      }
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: _isIos
            ? null
            : WebAuthenticationOptions(
                clientId: _env.appleServiceId,
                redirectUri: Uri.parse(_env.appleRedirectUri),
              ),
      );
      // The Android web flow has no `userIdentifier`: the user is the
      // identity token's `sub` (the server verifies the token).
      final claims = JwtUtils.claims(credential.identityToken);
      final id = credential.userIdentifier ?? claims?['sub'] as String?;
      if (id == null || id.isEmpty) {
        throw AppExceptions(appL10n.kSocialSignInFailed);
      }
      final name = [
        credential.givenName,
        credential.familyName,
      ].whereType<String>().join(' ').trim();
      return SocialAccount(
        provider: SocialProvider.apple,
        id: id,
        email: credential.email ?? claims?['email'] as String?,
        name: name.isEmpty ? null : name,
        idToken: credential.identityToken,
      );
    } on SignInWithAppleAuthorizationException catch (e, st) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      AppLogger.error(
        'Apple sign-in failed: ${e.code}',
        tag: _tag,
        error: e,
        stackTrace: st,
      );
      throw AppExceptions(appL10n.kSocialSignInFailed);
    } on SignInWithAppleException catch (e, st) {
      AppLogger.error(
        'Apple sign-in failed',
        tag: _tag,
        error: e,
        stackTrace: st,
      );
      throw AppExceptions(appL10n.kSocialSignInFailed);
    }
  }

  @override
  Future<void> signOut() async {
    // Apple has no client-side session to clear.
    if (_googleInit == null) return;
    try {
      await _googleInit;
      await GoogleSignIn.instance.signOut();
    } on Object catch (e) {
      AppLogger.warning('Google sign-out failed', tag: _tag, error: e);
    }
  }
}
