import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/logout/logout_cubit.dart';
import '../../../chat/presentation/bloc/unread_chats/unread_chats_cubit.dart';
import '../../../chat/presentation/screens/conversations_screen.dart';
import '../../../chat/presentation/widgets/chat_unread_badge.dart';
import '../../../static_pages/presentation/screens/static_page_screen.dart';
import '../bloc/delete_account/delete_account_cubit.dart';
import '../bloc/profile/profile_cubit.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_tile.dart';
import 'change_password_screen.dart';
import 'payment_screen.dart';
import 'personal_details_screen.dart';

/// Profile tab: dark header with the photo, name, email and the menu.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    // ProfileCubit comes from DashboardShell (synced once at dashboard start).
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<LogoutCubit>()),
        BlocProvider(create: (_) => getIt<DeleteAccountCubit>()),
        if (_showMessages)
          BlocProvider(
            create: (_) {
              final cubit = getIt<UnreadChatsCubit>();
              unawaited(cubit.load());
              return cubit;
            },
          ),
      ],
      child: const _ProfileView(),
    );
  }
}

// TODO(next-phase): chat ships in the next phase. Set to true to show the
// Messages tile (and load its unread count) again.
const _showMessages = false;

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _openStaticPage(BuildContext context, StaticPage page) =>
      unawaited(context.push(StaticPageScreen.routeName, extra: page));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final user = context.watch<ProfileCubit>().state.user;
    final items = <(Key, String, String, VoidCallback?)>[
      (
        ProfileWidgetKeys.personalDetailsTile,
        Assets.svgs.profile1.path,
        l10n.kPersonalDetails,
        () async {
          // Personal Details may save the profile; show it on return.
          await context.push(PersonalDetailsScreen.routeName);
          if (context.mounted) context.read<ProfileCubit>().syncFromSession();
        },
      ),
      (
        ProfileWidgetKeys.changePasswordTile,
        Assets.svgs.lock1.path,
        l10n.kChangePassword,
        () => context.push(ChangePasswordScreen.routeName),
      ),
      (
        ProfileWidgetKeys.paymentTile,
        Assets.svgs.moneys.path,
        l10n.kPayment,
        () => context.push(PaymentScreen.routeName),
      ),
      (
        ProfileWidgetKeys.disclaimerTile,
        Assets.svgs.warning.path,
        l10n.kDisclaimer,
        () => _openStaticPage(context, StaticPage.disclaimer),
      ),
      (
        ProfileWidgetKeys.termsTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kTermsAndConditions,
        () => _openStaticPage(context, StaticPage.termsAndConditions),
      ),
      (
        ProfileWidgetKeys.privacyPolicyTile,
        Assets.svgs.privacyPolicy.path,
        l10n.kPrivacyPolicy,
        () => _openStaticPage(context, StaticPage.privacyPolicy),
      ),
      (
        ProfileWidgetKeys.refundPolicyTile,
        Assets.svgs.refundPolicy.path,
        l10n.kRefundPolicy,
        () => _openStaticPage(context, StaticPage.refundPolicy),
      ),
      (
        ProfileWidgetKeys.copyrightTile,
        Assets.svgs.copyright.path,
        l10n.kCopyright,
        () => _openStaticPage(context, StaticPage.copyright),
      ),
      (
        ProfileWidgetKeys.helpTile,
        Assets.svgs.help.path,
        l10n.kHelp,
        () => _openStaticPage(context, StaticPage.help),
      ),
    ];
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          // The cached user stays on screen; a failed refresh only alerts.
          listenWhen: (previous, current) =>
              previous.apiStatus != current.apiStatus &&
              current.apiStatus.isError,
          listener: (_, state) =>
              alertService.showErrorMessage(state.errorMessage ?? ''),
        ),
        BlocListener<DeleteAccountCubit, DeleteAccountState>(
          listenWhen: (previous, current) => previous != current,
          listener: _onDeleteAccountStatus,
        ),
      ],
      child: AppLoadingOverlayListener<LogoutCubit, ApiStatus>(
        isLoading: (status) => status.isLoading,
        child:
            AppLoadingOverlayListener<DeleteAccountCubit, DeleteAccountState>(
              isLoading: (state) => state.apiStatus.isLoading,
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: AppSystemUi.light,
                child: Scaffold(
                  key: ProfileWidgetKeys.page,
                  // The title bar stays pinned; the photo scrolls with the
                  // menu and slides under the bar.
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProfileHeader(title: l10n.kProfile),
                      Expanded(
                        child:
                            SingleChildScrollView(
                              key: ProfileWidgetKeys.scrollView,
                              // Clamped: an iOS bounce would pull the dark band down and
                              // open a white gap under the title bar.
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: ClampingScrollPhysics(),
                              ),
                              // Clears the dashboard's floating ride card.
                              padding: EdgeInsets.only(
                                bottom: context.bottomInset,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ProfileAvatarBand(imageUrl: user?.profilePic),
                                  Padding(
                                    padding: AppSpacing.screen,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        AppSpacing.vGapSm,
                                        _UserInfo(user: user),
                                        AppSpacing.vGapLg,
                                        if (_showMessages) ...[
                                          const _MessagesTile(),
                                          AppSpacing.vGapSm,
                                        ],
                                        for (final (key, icon, title, onTap)
                                            in items) ...[
                                          ProfileMenuTile(
                                            key: key,
                                            iconPath: icon,
                                            title: title,
                                            onTap: onTap,
                                          ),
                                          AppSpacing.vGapSm,
                                        ],
                                        ProfileMenuTile(
                                          key: ProfileWidgetKeys
                                              .deleteAccountTile,
                                          iconPath: Assets.svgs.bin.path,
                                          title: l10n.kDeleteAccount,
                                          showChevron: false,
                                          onTap: () =>
                                              _confirmDeleteAccount(context),
                                        ),
                                        AppSpacing.vGapSm,
                                        ProfileMenuTile(
                                          key: ProfileWidgetKeys.logoutButton,
                                          iconPath: Assets.svgs.logout.path,
                                          title: l10n.kLogout,
                                          showChevron: false,
                                          destructive: true,
                                          onTap: () => _confirmLogout(context),
                                        ),
                                        AppSpacing.vGapLg,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ).withPullToRefresh(
                              onRefresh: context.read<ProfileCubit>().refresh,
                            ),
                      ),
                    ],
                  ),
                  backgroundColor: colors.surface,
                ),
              ),
            ),
      ),
    );
  }
}

Future<void> _confirmDeleteAccount(BuildContext context) async {
  final l10n = context.l10n;
  final deleteAccount = context.read<DeleteAccountCubit>();
  final confirmed = await AppDialog.show(
    context,
    icon: UniversalImage(path: Assets.svgs.cross.path),
    title: l10n.kDeleteAccountTitle,
    message: l10n.kDeleteAccountMessage,
    confirmLabel: l10n.kDeleteAccount,
    cancelLabel: l10n.kCancel,
    tone: AppDialogTone.neutral,
  );
  if (confirmed) await deleteAccount.deleteAccount();
}

/// Success clears the session (the router then shows Welcome).
void _onDeleteAccountStatus(BuildContext context, DeleteAccountState state) {
  if (state.apiStatus.isError) {
    alertService.showErrorMessage(state.errorMessage ?? '');
  }
  if (state.apiStatus.isSuccess) {
    final message = state.successMessage ?? '';
    alertService.showSuccessMessage(
      message.isEmpty ? context.l10n.kAccountDeleted : message,
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  final l10n = context.l10n;
  final logout = context.read<LogoutCubit>();
  final confirmed = await AppDialog.show(
    context,
    icon: UniversalImage(path: Assets.svgs.logout.path),
    title: l10n.kLogoutTitle,
    message: l10n.kLogoutMessage,
    confirmLabel: l10n.kLogout,
    ringedIcon: false,
  );
  if (confirmed) await logout.logout();
}

class _UserInfo extends StatelessWidget {
  const _UserInfo({required this.user});

  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = user?.fullName.trim() ?? '';
    final email = user?.email.trim() ?? '';
    return Column(
      children: [
        Text(
          name.isEmpty ? AppStrings.emptyValue : name,
          key: ProfileWidgetKeys.nameText,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        if (email.isNotEmpty) ...[
          AppSpacing.vGapXs,
          Text(
            email,
            key: ProfileWidgetKeys.emailText,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Messages, with the count of chats holding unread messages. The count is
/// refreshed after the inbox is left.
class _MessagesTile extends StatelessWidget {
  const _MessagesTile();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<UnreadChatsCubit, int, int>(
        selector: (count) => count,
        builder: (context, count) => ProfileMenuTile(
          key: ProfileWidgetKeys.messagesTile,
          iconPath: Assets.svgs.message.path,
          title: context.l10n.kMessages,
          trailing: ChatUnreadBadge(
            key: ProfileWidgetKeys.messagesUnreadBadge,
            count: count,
          ),
          onTap: () async {
            final unread = context.read<UnreadChatsCubit>();
            await context.push(ConversationsScreen.routeName);
            await unread.refresh();
          },
        ),
      );
}
