import '../../enums/enums.dart';
import 'social_account.dart';

/// Signs the user in with a provider's native SDK (no Firebase) and returns
/// the provider account. Our API then creates or finds the rider.
abstract class BaseSocialAuthService {
  /// Whether [provider] is configured for the running platform (its env keys
  /// are set). Unconfigured providers fail with a readable message.
  bool isConfigured(SocialProvider provider);

  /// Shows the provider's sign-in. Returns null when the user cancels; throws
  /// an `AppExceptions` with a readable message on any other failure.
  Future<SocialAccount?> signIn(SocialProvider provider);

  /// Forgets the provider session (best effort) so the next sign-in can pick
  /// another account. Called on logout.
  Future<void> signOut();
}
