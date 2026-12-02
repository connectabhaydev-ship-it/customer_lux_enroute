import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../auth/data/models/user_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/users/profile`: `data` is the signed-in rider, same shape as
  /// the login user.
  @override
  Future<UserModel> getProfile() async {
    final json = await _api.getApiService(url: ApiEndpoints.userProfile);
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return UserModel.fromJson(data);
  }
}
