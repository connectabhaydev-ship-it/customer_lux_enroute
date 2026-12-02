import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

@immutable
class ResendOtpParams {
  const ResendOtpParams({required this.mobile, required this.purpose});
  final String mobile;
  final OtpPurpose purpose;
}
