import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'user_entity.dart';

/// A signed-in session: tokens + the user.
@immutable
class SessionEntity extends Equatable {
  const SessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserEntity user;

  SessionEntity copyWith({
    String? accessToken,
    String? refreshToken,
    UserEntity? user,
  }) => SessionEntity(
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    user: user ?? this.user,
  );

  @override
  List<Object?> get props => [accessToken, refreshToken, user];
}
