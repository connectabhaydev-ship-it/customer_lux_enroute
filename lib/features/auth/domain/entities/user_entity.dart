import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;

  @override
  List<Object?> get props => [id, fullName, email, phone];
}
