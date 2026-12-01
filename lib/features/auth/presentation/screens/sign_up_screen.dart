import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/otp_purpose.dart';
import '../args/verify_otp_args.dart';
import '../bloc/sign_up/sign_up_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'login_screen.dart';
import 'verify_otp_screen.dart';

/// Create an account; on success the email code is verified next.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  static const String routeName = '/sign-up';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  /// Terms checkbox: widget-local form input (no setState).
  final _acceptedTerms = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _acceptedTerms.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms.value) {
      alertService.showErrorMessage(context.l10n.kAcceptTermsRequired);
      return;
    }
    context.read<SignUpBloc>().add(
      SignUpSubmitted(
        fullName: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
      ),
    );
  }

  void _onStatus(BuildContext context, SignUpState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      context.push(
        VerifyOtpScreen.routeName,
        extra: VerifyOtpArgs(
          email: _email.text.trim(),
          purpose: OtpPurpose.signUp,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hintColor = context.colors.onSurfaceVariant;
    return BlocProvider(
      create: (_) => getIt<SignUpBloc>(),
      child: BlocListener<SignUpBloc, SignUpState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.signUpPage,
            title: l10n.kCreateYourAccount,
            subtitle: l10n.kCreateAccountSubtitle,
            children: [
              FieldTitle(l10n.kFullName),
              CustomFormField(
                key: AuthWidgetKeys.signUpFullNameField,
                controller: _name,
                focusNode: _nameFocus,
                nextFocusNode: _emailFocus,
                hintText: l10n.kEnterFullName,
                prefixIcon: Assets.svgs.person.svg(
                  colorFilter: ColorFilter.mode(hintColor, BlendMode.srcIn),
                ),
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: AppValidators.name,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kEmailAddress),
              EmailField(
                key: AuthWidgetKeys.signUpEmailField,
                controller: _email,
                focusNode: _emailFocus,
                nextFocusNode: _phoneFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPhoneNumber),
              PhoneField(
                key: AuthWidgetKeys.signUpPhoneField,
                controller: _phone,
                focusNode: _phoneFocus,
                nextFocusNode: _passwordFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPassword),
              PasswordField(
                key: AuthWidgetKeys.signUpPasswordField,
                controller: _password,
                focusNode: _passwordFocus,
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
              AppSpacing.vGapSm,
              ValueListenableBuilder<bool>(
                valueListenable: _acceptedTerms,
                builder: (_, accepted, _) => AppCheckbox(
                  key: AuthWidgetKeys.signUpTermsCheckbox,
                  value: accepted,
                  label: l10n.kAgreeToTerms,
                  onChanged: (value) => _acceptedTerms.value = value,
                ),
              ),
              AppSpacing.vGapLg,
              BlocBuilder<SignUpBloc, SignUpState>(
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.signUpCreateAccountButton,
                  label: l10n.kCreateAccount,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapLg,
              AppRichTextLink(
                key: AuthWidgetKeys.signUpLoginLink,
                text: l10n.kHaveAccount,
                linkText: l10n.kLogIn,
                onTap: () => context.pushReplacement(LoginScreen.routeName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
