import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.profilePic,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;

  /// Photo URL; `null` when the user has none.
  final String? profilePic;

  /// This user updated with [newer]'s values; an empty or missing value in
  /// [newer] keeps the current one. Login and profile responses merge this way.
  UserEntity mergedWith(UserEntity newer) {
    String pick(String current, String next) =>
        next.trim().isEmpty ? current : next;
    String? pickOptional(String? current, String? next) =>
        next == null || next.trim().isEmpty ? current : next;
    return UserEntity(
      id: pick(id, newer.id),
      fullName: pick(fullName, newer.fullName),
      email: pick(email, newer.email),
      phone: pickOptional(phone, newer.phone),
      profilePic: pickOptional(profilePic, newer.profilePic),
    );
  }

  @override
  List<Object?> get props => [id, fullName, email, phone, profilePic];
}
