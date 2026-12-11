import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../rating/presentation/bloc/retry_tip_cubit.dart';
import '../../../rating/presentation/widgets/retry_tip_sheet.dart';
import '../../domain/entities/trip_entity.dart';

/// "Retry Tip" on Trip Details: asks for the amount and card
/// ([RetryTipSheet]), charges the tip and toasts the outcome. It goes away
/// once the trip's tip is paid.
class TripRetryTipButton extends StatelessWidget {
  const TripRetryTipButton({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RetryTipCubit>(param1: trip.id),
    child: BlocConsumer<RetryTipCubit, RetryTipState>(
      listenWhen: (a, b) => a.apiStatus != b.apiStatus,
      listener: _onResult,
      builder: (context, state) => AppButton.primary(
        key: TripHistoryWidgetKeys.detailsRetryTipButton,
        label: context.l10n.kRetryTip,
        isLoading: state.apiStatus.isLoading,
        onPressed: () => _retry(context),
      ),
    ),
  );

  Future<void> _retry(BuildContext context) async {
    final cubit = context.read<RetryTipCubit>();
    final choice = await RetryTipSheet.show(
      context,
      tip: trip.tipAmount,
      cardId: trip.cardId,
    );
    // Closed while the sheet was open: the tip was paid meanwhile.
    if (choice == null || cubit.isClosed) return;
    await cubit.retry(tip: choice.tip, cardId: choice.cardId);
  }

  void _onResult(BuildContext context, RetryTipState state) {
    final l10n = context.l10n;
    if (state.errorMessage case final message?) {
      alertService.showErrorMessage(
        message.isEmpty ? l10n.kTipFailedMessage : message,
      );
    } else if (state.successMessage case final message?) {
      alertService.showSuccessMessage(
        message.isEmpty ? l10n.kTipPaid : message,
      );
    }
  }
}
