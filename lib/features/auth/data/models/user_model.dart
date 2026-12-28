import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/user_entity.dart';

@immutable
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.profilePic,
    super.socialProvider,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: '${json['userId'] ?? ''}',
    fullName: json['firstName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['mobile'] as String?,
    profilePic: _nonEmpty(json['profilePic']),
    // Local only: written by [toJson] into the stored session.
    socialProvider: SocialProvider.values.asNameMap()[json['socialProvider']],
  );

  /// The API sends `""` for "no photo".
  static String? _nonEmpty(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  factory UserModel.fromEntity(UserEntity e) => UserModel(
    id: e.id,
    fullName: e.fullName,
    email: e.email,
    phone: e.phone,
    profilePic: e.profilePic,
    socialProvider: e.socialProvider,
  );

  Map<String, dynamic> toJson() => {
    'userId': id,
    'firstName': fullName,
    'email': email,
    'mobile': phone,
    'profilePic': profilePic,
    'socialProvider': socialProvider?.name,
  };
}
