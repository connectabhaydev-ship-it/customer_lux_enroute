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
    id: '${json['id'] ?? ''}',
    fullName: json['fullName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String?,
  );

  factory UserModel.fromEntity(UserEntity e) =>
      UserModel(id: e.id, fullName: e.fullName, email: e.email, phone: e.phone);

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
  };
}
