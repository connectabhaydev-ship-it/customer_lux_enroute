import 'package:meta/meta.dart';

@immutable
class ResetPasswordParams {
  const ResetPasswordParams({required this.resetToken, required this.password});
  final String resetToken;
  final String password;
}
