import 'package:dartz/dartz.dart';

import '../../../auth/domain/entities/user_entity.dart';

abstract class ProfileRepository {
  /// Fetches the profile and saves it merged with the session user.
  Future<Either<Exception, UserEntity>> getProfile();
}
