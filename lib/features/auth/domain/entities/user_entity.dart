import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

@immutable
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.profilePic,
    this.socialProvider,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;

  /// Photo URL; `null` when the user has none.
  final String? profilePic;

  /// How this session signed in: the provider, or null for email + password.
  /// Set locally at social login; the API doesn't send it.
  final SocialProvider? socialProvider;

  /// Changing a password needs the current one, which a social rider may not
  /// have.
  // TODO(auth): read the API's `hasPassword` once the backend sends it.
  bool get canChangePassword => socialProvider == null;

  /// This user marked as signed in with [provider].
  UserEntity signedInWith(SocialProvider provider) => UserEntity(
    id: id,
    fullName: fullName,
    email: email,
    phone: phone,
    profilePic: profilePic,
    socialProvider: provider,
  );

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
      socialProvider: newer.socialProvider ?? socialProvider,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    profilePic,
    socialProvider,
  ];
}
