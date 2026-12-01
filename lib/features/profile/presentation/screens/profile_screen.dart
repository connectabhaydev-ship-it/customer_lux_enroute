import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/logout/logout_cubit.dart';

/// Profile tab of the dashboard. For now only the title and Logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<LogoutCubit>(),
      child: AppScaffold(
        key: ProfileWidgetKeys.page,
        appBar: AppAppBar(title: l10n.kProfile),
        body: const SizedBox.shrink(),
        bottomAction: BlocBuilder<LogoutCubit, ApiStatus>(
          builder: (context, status) => AppButton.destructive(
            key: ProfileWidgetKeys.logoutButton,
            label: l10n.kLogout,
            isLoading: status.isLoading,
            onPressed: () => context.read<LogoutCubit>().logout(),
          ),
        ),
      ),
    );
  }
}
