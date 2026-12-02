import 'package:meta/meta.dart';

import '../../domain/entities/user_entity.dart';

@immutable
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.profilePic,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: '${json['userId'] ?? ''}',
    fullName: json['firstName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['mobile'] as String?,
    profilePic: _nonEmpty(json['profilePic']),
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
  );

  Map<String, dynamic> toJson() => {
    'userId': id,
    'firstName': fullName,
    'email': email,
    'mobile': phone,
    'profilePic': profilePic,
  };
}
