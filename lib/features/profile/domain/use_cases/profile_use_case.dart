import 'package:dartz/dartz.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/profile_repository.dart';

class ProfileUseCase {
  ProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Exception, UserEntity>> getProfile() =>
      _repository.getProfile();
}
