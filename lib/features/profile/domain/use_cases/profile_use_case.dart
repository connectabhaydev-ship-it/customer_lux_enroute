import 'package:dartz/dartz.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_update_result.dart';
import '../entities/update_profile_param.dart';
import '../repositories/profile_repository.dart';

class ProfileUseCase {
  ProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Exception, UserEntity>> getProfile() =>
      _repository.getProfile();

  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) => _repository.updateProfile(params);

  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) => _repository.updateProfilePhoto(filePath);
}
