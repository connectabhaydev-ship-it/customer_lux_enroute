import 'package:flutter/foundation.dart';

/// Route `extra` for [ResetPasswordScreen].
@immutable
class ResetPasswordArgs {
  const ResetPasswordArgs({required this.resetToken});

  final String resetToken;
}
