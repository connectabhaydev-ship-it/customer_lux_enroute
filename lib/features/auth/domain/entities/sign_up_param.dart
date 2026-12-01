import 'package:meta/meta.dart';

@immutable
class SignUpParams {
  const SignUpParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });
  final String fullName;
  final String email;
  final String phone;
  final String password;
}
