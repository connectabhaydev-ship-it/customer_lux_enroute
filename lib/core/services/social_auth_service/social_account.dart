import 'package:meta/meta.dart';

import '../../enums/enums.dart';

/// The account a provider returned after the user signed in. Apple sends
/// the email and name only on the very first sign-in, so they may be null.
@immutable
class SocialAccount {
  const SocialAccount({
    required this.provider,
    required this.id,
    this.email,
    this.name,
    this.photoUrl,
    this.idToken,
  });

  final SocialProvider provider;

  /// The provider's stable user id (Google `sub`, Apple `userIdentifier`).
  final String id;
  final String? email;
  final String? name;
  final String? photoUrl;

  /// Signed ID token (Google ID token, Apple identity token). The API
  /// verifies it and reads the id and verified email from it.
  final String? idToken;
}
