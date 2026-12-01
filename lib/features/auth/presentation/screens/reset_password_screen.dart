import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/reset_password_args.dart';
import '../bloc/reset_password/reset_password_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'login_screen.dart';

/// Set a new password with the verified reset token, then sign in again.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({required this.args, super.key});

  static const String routeName = '/reset-password';

  final ResetPasswordArgs args;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ResetPasswordBloc>().add(
      ResetPasswordSubmitted(
        resetToken: widget.args.resetToken,
        password: _password.text,
      ),
    );
  }

  void _onStatus(BuildContext context, ResetPasswordState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      alertService.showSuccessMessage(context.l10n.kPasswordResetDone);
      context.go(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<ResetPasswordBloc>(),
      child: BlocListener<ResetPasswordBloc, ResetPasswordState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.resetPasswordPage,
            title: l10n.kSetNewPassword,
            subtitle: l10n.kSetNewPasswordSubtitle,
            children: [
              FieldTitle(l10n.kPassword),
              PasswordField(
                key: AuthWidgetKeys.resetPasswordField,
                controller: _password,
                focusNode: _passwordFocus,
                nextFocusNode: _confirmFocus,
                validator: AppValidators.password,
                autofillHints: const [AutofillHints.newPassword],
              ),
              AppSpacing.vGapXs,
              Text(
                l10n.kPasswordRuleHint,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kConfirmPassword),
              PasswordField.confirm(
                key: AuthWidgetKeys.resetPasswordConfirmField,
                passwordController: _password,
                controller: _confirm,
                focusNode: _confirmFocus,
              ),
              AppSpacing.vGapLg,
              BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.resetPasswordButton,
                  label: l10n.kResetPassword,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              Text(
                l10n.kResetPasswordFootnote,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
