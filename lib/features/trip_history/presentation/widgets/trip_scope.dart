import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/trip_details_cubit.dart';
import '../bloc/trip_details_state.dart';
import '../screens/trip_history_screen.dart';

/// Gives a trip screen its trip, kept live: a push about the trip rebuilds
/// [builder] with the new one. [trip] (from a list) shows at once with no
/// call; with only [tripId] (a notification) the trip is loaded once. If it
/// can't be loaded and nothing is cached, the error is toasted and Trip
/// history opens.
class TripScope extends StatelessWidget {
  const TripScope({
    required this.tripId,
    required this.builder,
    this.trip,
    super.key,
  });

  final String tripId;
  final TripEntity? trip;
  final Widget Function(BuildContext context, TripEntity trip) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<TripDetailsCubit>(param1: tripId)..open(trip),
    child: BlocConsumer<TripDetailsCubit, TripDetailsState>(
      listenWhen: (a, b) => a.errorMessage != b.errorMessage,
      listener: (context, state) {
        final message = state.errorMessage;
        if (message == null) return;
        alertService.showErrorMessage(message);
        if (state.trip == null) context.go(TripHistoryScreen.routeName);
      },
      builder: (context, state) {
        final current = state.trip;
        if (current != null) return builder(context, current);
        return const AppScaffold(
          key: TripHistoryWidgetKeys.tripLoadingPage,
          body: AppLoadingIndicator.page(),
        );
      },
    ),
  );
}
