import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../data_sources/remote/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required this._remote,
    required AuthRepository authRepository,
  }) : _auth = authRepository;

  final ProfileRemoteDataSource _remote;
  final AuthRepository _auth;

  /// Fetches the profile and merges it into the stored session user (one
  /// record with the login response). Returns the merged user.
  @override
  Future<Either<Exception, UserEntity>> getProfile() => guardCall(() async {
    final user = await _remote.getProfile();
    return await _auth.updateCurrentUser(user) ?? user;
  });
}
