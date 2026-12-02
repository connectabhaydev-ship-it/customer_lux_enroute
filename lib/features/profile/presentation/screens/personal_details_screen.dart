import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../bloc/profile/profile_cubit.dart';

/// Personal Details (read-only, "Edit" action) and Edit Profile
/// ([editing], "Save Changes") — one screen so the form is defined once.
class PersonalDetailsScreen extends StatelessWidget {
  const PersonalDetailsScreen({this.editing = false, super.key});

  static const String routeName = '/profile/personal-details';
  static const String editRouteName = '$routeName/$editPath';

  /// Path segments, relative to the parent route.
  static const String path = 'personal-details';
  static const String editPath = 'edit';

  final bool editing;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProfileCubit>(),
    child: _PersonalDetailsView(editing: editing),
  );
}

class _PersonalDetailsView extends StatefulWidget {
  const _PersonalDetailsView({required this.editing});

  final bool editing;

  @override
  State<_PersonalDetailsView> createState() => _PersonalDetailsViewState();
}

class _PersonalDetailsViewState extends State<_PersonalDetailsView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final ValueNotifier<CountryPhoneMetadata> _country;
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().state.user;
    _name = TextEditingController(text: user?.fullName);
    _email = TextEditingController(text: user?.email);
    final phone = CountryPhones.split(user?.phone);
    _country = ValueNotifier(phone.country);
    _phone = TextEditingController(text: phone.nationalNumber);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  void _openEdit() => context.push(PersonalDetailsScreen.editRouteName);

  void _save() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // TODO(profile): send to the update-profile API once it's available, then pop.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.editing;
    return AppScaffold(
      key: editing
          ? ProfileWidgetKeys.editProfilePage
          : ProfileWidgetKeys.personalDetailsPage,
      appBar: AppAppBar(
        title: editing ? l10n.kEditProfile : l10n.kPersonalDetails,
        actions: [
          if (!editing)
            AppTextLink(
              key: ProfileWidgetKeys.personalDetailsEditButton,
              text: l10n.kEdit,
              onTap: _openEdit,
            ),
        ],
      ),
      scrollable: true,
      bottomAction: editing
          ? AppButton.primary(
              key: ProfileWidgetKeys.editProfileSaveButton,
              label: l10n.kSaveChanges,
              onPressed: _save,
            )
          : null,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapLg,
            Center(
              child: AppAvatar(
                key: ProfileWidgetKeys.personalDetailsAvatarImage,
                size: AppSizes.avatarProfile,
                // TODO(profile): photo picker + upload once approved.
                onEdit: editing ? () {} : _openEdit,
              ),
            ),
            AppSpacing.vGapXl,
            FieldTitle(l10n.kFullName),
            NameField(
              key: ProfileWidgetKeys.personalDetailsNameField,
              controller: _name,
              focusNode: _nameFocus,
              nextFocusNode: _emailFocus,
              enabled: editing,
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kEmailAddress),
            EmailField(
              key: ProfileWidgetKeys.personalDetailsEmailField,
              controller: _email,
              focusNode: _emailFocus,
              nextFocusNode: _phoneFocus,
              enabled: editing,
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kPhoneNumber),
            PhoneField(
              key: ProfileWidgetKeys.personalDetailsPhoneField,
              country: _country,
              controller: _phone,
              focusNode: _phoneFocus,
              enabled: editing,
              onFieldSubmitted: (_) => _save(),
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
