import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/cancel_trip_cubit.dart';
import '../bloc/cancel_trip_state.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/trip_ride_summary.dart';
import '../widgets/trip_route_map.dart';
import 'trip_details_screen.dart';
import 'trip_history_screen.dart';

/// Cancel Ride / Cancelled Ride, driven by the trip's [TripStatus]:
/// - not cancelled: "Cancel this scheduled ride?" with "Keep my ride" (back)
///   and "Confirm Cancellation" (confirm dialog, then the cancelled view);
/// - cancelled: "This ride was cancelled", the fee charged (or none),
///   "View trip details" (payment / refund), then "Back to past rides".
class CancelTripScreen extends StatelessWidget {
  const CancelTripScreen({required this.trip, super.key});

  final TripEntity trip;

  /// Cancel Ride, from trip details.
  static const String path = 'cancel';
  static const String routeName = '${TripDetailsScreen.routeName}/$path';

  /// Cancelled Ride, directly under Trip History so back returns to the list.
  static const String cancelledPath = 'cancelled';
  static const String cancelledRouteName =
      '${TripHistoryScreen.routeName}/$cancelledPath';

  bool get _cancelled => trip.status == TripStatus.cancelled;

  Future<void> _confirm(BuildContext context) async {
    final cubit = context.read<CancelTripCubit>();
    if (!await confirmCancelRide(context) || cubit.isClosed) return;
    await cubit.cancel(trip.id);
  }

  /// Error → toast; cancelled → toast, then the cancelled view.
  void _onStatus(BuildContext context, CancelTripState state) {
    if (state.cancelStatus.isError) {
      final message = state.errorMessage;
      if (message != null) alertService.showErrorMessage(message);
      return;
    }
    if (!state.cancelStatus.isSuccess) return;
    final message = state.successMessage ?? '';
    alertService.showSuccessMessage(
      message.isEmpty ? context.l10n.kRideCancelledMessage : message,
    );
    context.go(
      cancelledRouteName,
      extra: state.cancelledTrip ?? trip.copyWith(status: TripStatus.cancelled),
    );
  }

  /// The cancelled view needs no API; Cancel Ride loads the charges preview.
  @override
  Widget build(BuildContext context) => _cancelled
      ? _buildPage(context)
      : BlocProvider(
          create: (_) => getIt<CancelTripCubit>()..loadQuote(trip.id),
          child: BlocListener<CancelTripCubit, CancelTripState>(
            listenWhen: (a, b) => a.cancelStatus != b.cancelStatus,
            listener: _onStatus,
            child: Builder(builder: _buildPage),
          ),
        );

  /// The fee charged ("A cancellation fee of \$15 was charged."), or
  /// "No cancellation charge".
  /// The amount is `cancellationBreakdown.amount`; without the bill (an
  /// older cached trip) a fee shows without its amount.
  String _cancelledOutcome(AppLocalizations l10n) =>
      switch (trip.cancellationBreakdown) {
        final bill? when bill.isCharged => l10n.kCancellationFeeChargedAmount(
          CurrencyUtils.format(bill.amount, currencyCode: trip.currencyCode),
        ),
        null when trip.refundStatus == RefundStatus.feeCharged =>
          l10n.kCancellationFeeCharged,
        _ => l10n.kNoCancellationCharge,
      };

  Widget _buildPage(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return AppScaffold(
      key: TripHistoryWidgetKeys.cancelPage,
      appBar: AppAppBar(
        title: _cancelled ? l10n.kCancelledRide : l10n.kCancelRide,
      ),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TripRouteMap(key: TripHistoryWidgetKeys.cancelMap, trip: trip),
          AppSpacing.vGapLg,
          Text(
            _cancelled ? l10n.kRideWasCancelled : l10n.kCancelRideTitle,
            key: TripHistoryWidgetKeys.cancelTitleText,
            style: text.headlineSmall,
          ),
          AppSpacing.vGapSm,
          if (_cancelled)
            _Subtitle(text: _cancelledOutcome(l10n))
          else
            // The server's charges message ("Full refund …") once loaded.
            BlocBuilder<CancelTripCubit, CancelTripState>(
              buildWhen: (a, b) =>
                  a.quote != b.quote || a.quoteStatus != b.quoteStatus,
              builder: (context, state) {
                final message = state.quote?.message ?? '';
                return _Subtitle(
                  text: message.isEmpty ? l10n.kCancelRideSubtitle : message,
                ).skeletonize(loading: state.quoteStatus.isLoading);
              },
            ),
          AppSpacing.vGapMd,
          TripRideSummary(
            trip: trip,
            vehicleKey: TripHistoryWidgetKeys.cancelVehicleRow,
            routeKey: TripHistoryWidgetKeys.cancelRouteBox,
          ),
          AppSpacing.vGapLg,
          if (_cancelled) ...[
            AppButton.secondary(
              key: TripHistoryWidgetKeys.cancelViewDetailsButton,
              label: l10n.kViewTripDetails,
              onPressed: () =>
                  context.push(TripDetailsScreen.routeName, extra: trip),
            ),
            AppSpacing.vGapMd,
            AppButton.primary(
              key: TripHistoryWidgetKeys.cancelBackToPastButton,
              label: l10n.kBackToPastRides,
              onPressed: () =>
                  context.go(TripHistoryScreen.location(TripHistoryTab.past)),
            ),
            AppSpacing.vGapLg,
          ],
          if (!_cancelled) ...[
            // Locked (dimmed) while the cancellation is being sent.
            BlocSelector<CancelTripCubit, CancelTripState, bool>(
              selector: (state) => state.cancelStatus.isLoading,
              builder: (context, cancelling) => AppButton.primary(
                key: TripHistoryWidgetKeys.cancelKeepRideButton,
                label: l10n.kKeepMyRide,
                onPressed: cancelling ? null : () => context.pop(),
              ),
            ),
            AppSpacing.vGapMd,
            BlocBuilder<CancelTripCubit, CancelTripState>(
              buildWhen: (a, b) => a.cancelStatus != b.cancelStatus,
              builder: (context, state) => AppButton.secondary(
                key: TripHistoryWidgetKeys.cancelConfirmButton,
                label: l10n.kConfirmCancellation,
                isLoading: state.cancelStatus.isLoading,
                onPressed: () => _confirm(context),
              ),
            ),
            AppSpacing.vGapLg,
          ],
        ],
      ),
    );
  }
}

/// Line under the title: the charges message, or "No cancellation charge".
class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    key: TripHistoryWidgetKeys.cancelSubtitleText,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}
