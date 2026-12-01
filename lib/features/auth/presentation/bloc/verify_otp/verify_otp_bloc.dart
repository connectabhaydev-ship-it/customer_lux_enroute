import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/otp_purpose.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'verify_otp_event.dart';
part 'verify_otp_state.dart';

// cache: off — auth flow with credentials, never persisted
class VerifyOtpBloc extends Bloc<VerifyOtpEvent, VerifyOtpState> {
  VerifyOtpBloc({required this._authUseCase}) : super(const VerifyOtpState()) {
    on<VerifyOtpSubmitted>(_onSubmitted);
    on<ResendOtpRequested>(_onResend);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    VerifyOtpSubmitted event,
    Emitter<VerifyOtpState> emit,
  ) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final params = VerifyOtpParams(
      email: event.email,
      otp: event.otp,
      purpose: event.purpose,
    );
    switch (event.purpose) {
      case OtpPurpose.signUp:
        final result = await _authUseCase.verifyEmail(params);
        result.fold(
          (e) => _fail(e, emit),
          (_) => emit(state.copyWith(apiStatus: ApiStatus.success)),
        );
      case OtpPurpose.resetPassword:
        final result = await _authUseCase.verifyResetOtp(params);
        result.fold(
          (e) => _fail(e, emit),
          (token) => emit(
            state.copyWith(apiStatus: ApiStatus.success, resetToken: token),
          ),
        );
    }
  }

  /// Resend failures surface as [VerifyOtpState.errorMessage]; the timer
  /// widget restarts on its own.
  Future<void> _onResend(
    ResendOtpRequested event,
    Emitter<VerifyOtpState> emit,
  ) async {
    final result = await _authUseCase.resendOtp(
      ResendOtpParams(email: event.email, purpose: event.purpose),
    );
    result.fold(
      (e) => _fail(e, emit),
      (_) => emit(state.copyWith(clearError: true)),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<VerifyOtpState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
