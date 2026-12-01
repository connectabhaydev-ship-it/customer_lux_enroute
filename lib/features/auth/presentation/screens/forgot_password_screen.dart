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
import '../args/verify_otp_args.dart';
import '../bloc/forgot_password/forgot_password_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'verify_otp_screen.dart';

/// Request a reset code by email, then verify it.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const String routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _emailFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordSubmitted(email: _email.text),
    );
  }

  void _onStatus(BuildContext context, ForgotPasswordState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      context.push(
        VerifyOtpScreen.routeName,
        extra: VerifyOtpArgs(
          email: _email.text.trim(),
          purpose: OtpPurpose.resetPassword,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<ForgotPasswordBloc>(),
      child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.forgotPasswordPage,
            title: l10n.kForgotPassword,
            subtitle: l10n.kForgotPasswordSubtitle,
            children: [
              FieldTitle(l10n.kEmailAddress),
              Builder(
                builder: (context) => EmailField(
                  key: AuthWidgetKeys.forgotPasswordEmailField,
                  controller: _email,
                  focusNode: _emailFocus,
                  onFieldSubmitted: (_) => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.forgotPasswordSendButton,
                  label: l10n.kSendVerificationCode,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
