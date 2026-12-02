import 'package:meta/meta.dart';

import '../../domain/entities/user_entity.dart';

@immutable
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: '${json['userId'] ?? ''}',
    fullName: json['firstName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['mobile'] as String?,
  );

  factory UserModel.fromEntity(UserEntity e) =>
      UserModel(id: e.id, fullName: e.fullName, email: e.email, phone: e.phone);

  Map<String, dynamic> toJson() => {
    'userId': id,
    'firstName': fullName,
    'email': email,
    'mobile': phone,
  };
}
