import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/update_profile_param.dart';
import '../bloc/profile/profile_cubit.dart';
import '../widgets/change_contact_dialog.dart';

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

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().state.user;
    _name = TextEditingController();
    _email = TextEditingController();
    _phone = TextEditingController();
    _country = ValueNotifier(CountryPhones.split(user?.phone).country);
    _fill(user);
  }

  /// Shows [user]'s values in the fields.
  void _fill(UserEntity? user) {
    _name.text = user?.fullName ?? '';
    _fillContact(user);
  }

  /// Email and phone only, so an edited name isn't overwritten after a
  /// contact change.
  void _fillContact(UserEntity? user) {
    _email.text = user?.email ?? '';
    final phone = CountryPhones.split(user?.phone);
    _country.value = phone.country;
    _phone.text = phone.nationalNumber;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  /// Edit saves to the stored session; show it on return (no API call).
  Future<void> _openEdit() async {
    await context.push(PersonalDetailsScreen.editRouteName);
    if (mounted) context.read<ProfileCubit>().syncFromSession();
  }

  /// Email / phone change in a dialog (saved there); show the stored result.
  Future<void> _changeContact(OtpChannel channel) async {
    context.unfocus();
    final cubit = context.read<ProfileCubit>();
    final saved = await ChangeContactDialog.show(
      context,
      channel: channel,
      currentPhone: cubit.state.user?.phone,
    );
    if (saved ?? false) cubit.syncFromSession();
  }

  /// Camera / gallery dialog → crop → upload → save the URL (`PUT`).
  Future<void> _changePhoto() async {
    context.unfocus();
    final cubit = context.read<ProfileCubit>();
    if (cubit.state.photoStatus.isLoading) return;
    final picked = await getIt<BaseFilePickerService>().pickImage();
    if (picked == null || !mounted) return;
    await cubit.updatePhoto(picked.path);
  }

  void _onPhotoStatus(BuildContext context, ProfileState state) {
    if (state.photoStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.photoStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kProfilePhotoUpdated : message,
      );
    }
  }

  /// Save is enabled only when the name differs from the stored one.
  bool _hasChanges(UserEntity? user) =>
      _name.text.trim() != (user?.fullName ?? '').trim();

  void _save() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<ProfileCubit>();
    // Email / phone are changed through their own sheet.
    cubit.updateProfile(
      UpdateProfileParams(
        fullName: _name.text,
        profilePic: cubit.state.user?.profilePic,
      ),
    );
  }

  void _onStatus(BuildContext context, ProfileState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kProfileUpdated : message,
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.editing;
    // Narrow screens: "Change" goes under its field, so the value isn't cut.
    final linkBelow = MediaQuery.sizeOf(context).width < AppBreakpoints.narrow;
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (a, b) => a.user != b.user,
          listener: (_, state) =>
              editing ? _fillContact(state.user) : _fill(state.user),
        ),
        if (editing) ...[
          BlocListener<ProfileCubit, ProfileState>(
            listenWhen: (a, b) => a.apiStatus != b.apiStatus,
            listener: _onStatus,
          ),
          BlocListener<ProfileCubit, ProfileState>(
            listenWhen: (a, b) => a.photoStatus != b.photoStatus,
            listener: _onPhotoStatus,
          ),
        ],
      ],
      child: AppScaffold(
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
            ? BlocBuilder<ProfileCubit, ProfileState>(
                buildWhen: (a, b) =>
                    a.apiStatus != b.apiStatus || a.user != b.user,
                builder: (_, state) => ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _name,
                  builder: (_, _, _) => AppButton.primary(
                    key: ProfileWidgetKeys.editProfileSaveButton,
                    label: l10n.kSaveChanges,
                    onPressed: _hasChanges(state.user) ? _save : null,
                    isLoading: state.apiStatus.isLoading,
                  ),
                ),
              )
            : null,
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: BlocBuilder<ProfileCubit, ProfileState>(
                  buildWhen: (a, b) =>
                      a.user?.profilePic != b.user?.profilePic ||
                      a.photoStatus != b.photoStatus,
                  builder: (_, state) => AppAvatar(
                    key: ProfileWidgetKeys.personalDetailsAvatarImage,
                    imageUrl: state.user?.profilePic,
                    size: AppSizes.avatarProfile,
                    onEdit: editing ? _changePhoto : null,
                  ).skeletonize(loading: state.photoStatus.isLoading),
                ),
              ),
              AppSpacing.vGapXl,
              FieldTitle(l10n.kFullName),
              NameField(
                key: ProfileWidgetKeys.personalDetailsNameField,
                controller: _name,
                focusNode: _nameFocus,
                enabled: editing,
                onFieldSubmitted: (_) {
                  if (_hasChanges(context.read<ProfileCubit>().state.user)) {
                    _save();
                  }
                },
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kEmailAddress),
              EmailField(
                key: ProfileWidgetKeys.personalDetailsEmailField,
                controller: _email,
                enabled: editing,
                readOnly: editing,
                suffix: editing && !linkBelow
                    ? FieldSuffixLink(
                        text: l10n.kChange,
                        key: ProfileWidgetKeys.editProfileEmailChangeButton,
                        onTap: () => _changeContact(OtpChannel.email),
                      )
                    : null,
              ),
              if (editing && linkBelow)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FieldSuffixLink(
                    text: l10n.kChange,
                    key: ProfileWidgetKeys.editProfileEmailChangeButton,
                    onTap: () => _changeContact(OtpChannel.email),
                  ),
                ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPhoneNumber),
              PhoneField(
                key: ProfileWidgetKeys.personalDetailsPhoneField,
                country: _country,
                controller: _phone,
                enabled: editing,
                readOnly: editing,
                suffix: editing && !linkBelow
                    ? FieldSuffixLink(
                        text: l10n.kChange,
                        key: ProfileWidgetKeys.editProfilePhoneChangeButton,
                        onTap: () => _changeContact(OtpChannel.phone),
                      )
                    : null,
              ),
              if (editing && linkBelow)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FieldSuffixLink(
                    text: l10n.kChange,
                    key: ProfileWidgetKeys.editProfilePhoneChangeButton,
                    onTap: () => _changeContact(OtpChannel.phone),
                  ),
                ),
              AppSpacing.vGapLg,
            ],
          ),
        ),
      ),
    );
  }
}
