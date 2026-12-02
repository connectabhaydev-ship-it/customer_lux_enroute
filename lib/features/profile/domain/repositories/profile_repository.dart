import 'package:dartz/dartz.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_update_result.dart';
import '../entities/update_profile_param.dart';

abstract class ProfileRepository {
  /// Fetches the profile and saves it merged with the session user.
  Future<Either<Exception, UserEntity>> getProfile();

  /// Saves [params] and merges the result into the session user.
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  );

  /// Uploads the image at [filePath], then saves its URL as the profile
  /// photo (merged into the session user like [updateProfile]).
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  );
}
