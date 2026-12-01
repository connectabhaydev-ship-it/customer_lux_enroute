import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/otp_purpose.dart';
import '../args/reset_password_args.dart';
import '../args/verify_otp_args.dart';
import '../bloc/verify_otp/verify_otp_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'reset_password_screen.dart';

/// One common code screen for sign-up and password reset.
/// Sign-up success starts the session (the router then shows Home); reset
/// success continues to [ResetPasswordScreen].
class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({required this.args, super.key});

  static const String routeName = '/verify-otp';

  final VerifyOtpArgs args;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _otpFocus = FocusNode();

  @override
  void dispose() {
    _otp.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<VerifyOtpBloc>().add(
      VerifyOtpSubmitted(
        email: widget.args.email,
        otp: _otp.text,
        purpose: widget.args.purpose,
      ),
    );
  }

  void _onStatus(BuildContext context, VerifyOtpState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess &&
        widget.args.purpose == OtpPurpose.resetPassword) {
      context.pushReplacement(
        ResetPasswordScreen.routeName,
        extra: ResetPasswordArgs(resetToken: state.resetToken ?? ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEmail = widget.args.channel == OtpChannel.email;
    return BlocProvider(
      create: (_) => getIt<VerifyOtpBloc>(),
      child: BlocListener<VerifyOtpBloc, VerifyOtpState>(
        listenWhen: (a, b) =>
            a.apiStatus != b.apiStatus || a.errorMessage != b.errorMessage,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.verifyOtpPage,
            title: isEmail ? l10n.kVerifyYourEmail : l10n.kVerifyYourPhone,
            subtitle: l10n.kEnterCodeSentTo(widget.args.email),
            children: [
              Builder(
                builder: (context) => OtpField(
                  controller: _otp,
                  focusNode: _otpFocus,
                  onCompleted: (_) => _submit(context),
                ),
              ),
              AppSpacing.vGapSm,
              Builder(
                builder: (context) => ResendCodeTimer(
                  onResend: () => context.read<VerifyOtpBloc>().add(
                    ResendOtpRequested(
                      email: widget.args.email,
                      purpose: widget.args.purpose,
                    ),
                  ),
                ),
              ),
              AppSpacing.vGapLg,
              BlocBuilder<VerifyOtpBloc, VerifyOtpState>(
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.verifyOtpVerifyButton,
                  label: l10n.kVerify,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              Center(
                child: AppTextLink(
                  key: AuthWidgetKeys.verifyOtpChangeLink,
                  text: isEmail ? l10n.kChangeEmail : l10n.kChangePhoneNumber,
                  onTap: () => context.pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
