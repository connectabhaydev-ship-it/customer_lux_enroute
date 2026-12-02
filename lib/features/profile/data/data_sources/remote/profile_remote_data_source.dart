import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../auth/data/models/user_model.dart';
import '../../../domain/entities/update_profile_param.dart';
import '../../models/request/update_profile_request_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();

  /// The updated user and the readable message (`''` for a plain "Success").
  Future<({UserModel user, String message})> updateProfile(
    UpdateProfileParams params,
  );
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/users/profile`: `data` is the signed-in rider, same shape as
  /// the login user.
  @override
  Future<UserModel> getProfile() async =>
      _userFrom(await _api.getApiService(url: ApiEndpoints.userProfile));

  /// `PUT /api/users`: `data` is the updated rider, same shape as the login
  /// and profile user.
  @override
  Future<({UserModel user, String message})> updateProfile(
    UpdateProfileParams params,
  ) async {
    final json = await _api.putApiService(
      url: ApiEndpoints.updateProfile,
      body: UpdateProfileRequestModel.fromEntity(params).toJson(),
    );
    return (user: _userFrom(json), message: ApiMessage.readable(json));
  }

  /// The user in the response's `data` (login / profile / update shape).
  UserModel _userFrom(dynamic json) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return UserModel.fromJson(data);
  }
}
