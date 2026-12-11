import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/social_login_param.dart';
import '../args/verify_otp_args.dart';
import '../bloc/social_phone/social_phone_cubit.dart';
import '../widgets/auth_form_layout.dart';
import 'verify_otp_screen.dart';

/// Social sign-up for a new rider: the API needs a verified mobile, so ask
/// for it, send the code, then verify it (which finishes the login).
class SocialPhoneScreen extends StatefulWidget {
  const SocialPhoneScreen({required this.account, super.key});

  static const String routeName = '/social-phone';

  /// The provider account from step 1.
  final SocialLoginParams account;

  @override
  State<SocialPhoneScreen> createState() => _SocialPhoneScreenState();
}

class _SocialPhoneScreenState extends State<SocialPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _phoneFocus = FocusNode();
  final _country = ValueNotifier(CountryPhones.defaultCountry);

  @override
  void dispose() {
    _phone.dispose();
    _phoneFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  String get _mobile => _country.value.fullNumber(_phone.text);

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<SocialPhoneCubit>().sendCode(_mobile);
  }

  void _onStatus(BuildContext context, SocialPhoneState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.message ?? '';
      if (message.isNotEmpty) alertService.showSuccessMessage(message);
      context.push(
        VerifyOtpScreen.routeName,
        extra: VerifyOtpArgs(
          recipient: _mobile,
          purpose: OtpPurpose.signUp,
          channel: OtpChannel.phone,
          socialLogin: widget.account,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<SocialPhoneCubit>(),
      child: BlocListener<SocialPhoneCubit, SocialPhoneState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.socialPhonePage,
            title: l10n.kAddPhoneNumber,
            subtitle: l10n.kAddPhoneNumberSubtitle,
            children: [
              FieldTitle(l10n.kPhoneNumber),
              Builder(
                builder: (context) => PhoneField(
                  key: AuthWidgetKeys.socialPhonePhoneField,
                  country: _country,
                  controller: _phone,
                  focusNode: _phoneFocus,
                  onFieldSubmitted: (_) => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              BlocBuilder<SocialPhoneCubit, SocialPhoneState>(
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.socialPhoneSendButton,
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
