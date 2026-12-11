import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'social_phone_state.dart';

/// Social sign-up step 2: sends the `UR` code to the rider's mobile
/// (`otp/create` fails if the mobile is already registered).
// cache: off — auth flow with credentials, never persisted
class SocialPhoneCubit extends Cubit<SocialPhoneState> {
  SocialPhoneCubit({required this._authUseCase})
    : super(const SocialPhoneState());

  final AuthUseCase _authUseCase;

  Future<void> sendCode(String mobile) async {
    emit(const SocialPhoneState(apiStatus: ApiStatus.loading));
    final result = await _authUseCase.resendOtp(
      ResendOtpParams(mobile: mobile, purpose: OtpPurpose.signUp),
    );
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? const SocialPhoneState()
            : SocialPhoneState(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (message) => emit(
        SocialPhoneState(apiStatus: ApiStatus.success, message: message),
      ),
    );
  }
}
