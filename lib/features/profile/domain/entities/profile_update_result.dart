import 'package:meta/meta.dart';

import '../../../auth/domain/entities/user_entity.dart';

/// The saved user (merged into the session) and the server's readable
/// message (`''` when it only says "Success").
@immutable
class ProfileUpdateResult {
  const ProfileUpdateResult({required this.user, required this.message});

  final UserEntity user;
  final String message;
}
