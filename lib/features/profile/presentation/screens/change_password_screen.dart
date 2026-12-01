import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Change Password: current, new and confirm-new password, "Save Changes".
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  static const String routeName = '/profile/$path';

  /// Path segment, relative to the parent route.
  static const String path = 'change-password';

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _currentFocus = FocusNode();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    _currentFocus.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _save() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // TODO(profile): send to the change-password API once it's available, then pop.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: ProfileWidgetKeys.changePasswordPage,
      appBar: AppAppBar(title: l10n.kChangePassword),
      scrollable: true,
      bottomAction: AppButton.primary(
        key: ProfileWidgetKeys.changePasswordSaveButton,
        label: l10n.kSaveChanges,
        onPressed: _save,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapLg,
            FieldTitle(l10n.kCurrentPassword),
            PasswordField(
              key: ProfileWidgetKeys.changePasswordCurrentField,
              toggleKey: ProfileWidgetKeys.changePasswordCurrentToggle,
              controller: _current,
              focusNode: _currentFocus,
              nextFocusNode: _newFocus,
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kNewPassword),
            PasswordField(
              key: ProfileWidgetKeys.changePasswordNewField,
              toggleKey: ProfileWidgetKeys.changePasswordNewToggle,
              controller: _new,
              focusNode: _newFocus,
              nextFocusNode: _confirmFocus,
              validator: (v) =>
                  AppValidators.newPassword(v, oldPassword: _current.text),
              autofillHints: const [AutofillHints.newPassword],
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kConfirmNewPassword),
            PasswordField.confirm(
              key: ProfileWidgetKeys.changePasswordConfirmField,
              toggleKey: ProfileWidgetKeys.changePasswordConfirmToggle,
              passwordController: _new,
              controller: _confirm,
              focusNode: _confirmFocus,
              hintText: l10n.kEnterYourPassword,
              onFieldSubmitted: (_) => _save(),
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
