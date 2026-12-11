/// A social sign-in provider (`POST /api/auth/social/login`).
///
/// [apiCode] is the API's `userType`; [idField] is the body field that
/// carries the provider's user id. The API also lists `facebook`, which the
/// app doesn't offer.
enum SocialProvider {
  google('google', 'googleId'),
  apple('apple', 'appleId');

  const SocialProvider(this.apiCode, this.idField);

  final String apiCode;
  final String idField;
}
