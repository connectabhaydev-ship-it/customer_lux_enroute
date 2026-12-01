import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/logout/logout_cubit.dart';

/// Placeholder until the Home feature is built (docs/plans/auth_plan.md):
/// proves the signed-in route and lets you log out.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<LogoutCubit>(),
      child: AppScaffold(
        key: HomeWidgetKeys.page,
        appBar: AppAppBar(title: l10n.kHome),
        body: AppEmptyState(title: l10n.kHome),
        bottomAction: BlocBuilder<LogoutCubit, ApiStatus>(
          builder: (context, status) => AppButton.destructive(
            key: HomeWidgetKeys.logoutButton,
            label: l10n.kLogout,
            isLoading: status.isLoading,
            onPressed: () => context.read<LogoutCubit>().logout(),
          ),
        ),
      ),
    );
  }
}
