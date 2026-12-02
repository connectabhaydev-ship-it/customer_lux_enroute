import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/profile_update_result.dart';
import '../../domain/entities/update_profile_param.dart';
import '../../domain/repositories/profile_repository.dart';
import '../data_sources/remote/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required this._remote,
    required AuthRepository authRepository,
    required BaseFileUploadService fileUploadService,
  }) : _auth = authRepository,
       _fileUpload = fileUploadService;

  final ProfileRemoteDataSource _remote;
  final AuthRepository _auth;
  final BaseFileUploadService _fileUpload;

  /// Fetches the profile and merges it into the stored session user (one
  /// record with the login response). Returns the merged user.
  @override
  Future<Either<Exception, UserEntity>> getProfile() => guardCall(() async {
    final user = await _remote.getProfile();
    return await _auth.updateCurrentUser(user) ?? user;
  });

  /// Saves the profile and merges the response user (same shape as login /
  /// profile) into the stored session user. No profile fetch follows.
  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) => guardCall(() => _save(params));

  /// Uploads the photo (S3), then sends only its URL in the profile `PUT`.
  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) => guardCall(() async {
    final url = await _fileUpload.uploadImage(filePath);
    return _save(UpdateProfileParams(profilePic: url));
  });

  Future<ProfileUpdateResult> _save(UpdateProfileParams params) async {
    final response = await _remote.updateProfile(params);
    final user = await _auth.updateCurrentUser(response.user) ?? response.user;
    return ProfileUpdateResult(user: user, message: response.message);
  }
}
