import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../../trip_history/presentation/screens/trip_history_screen.dart';
import '../../domain/entities/rating_question.dart';
import '../bloc/rate_driver_cubit.dart';
import '../bloc/rating_questions_cubit.dart';

/// Rate Driver, after the ride is completed (Review design): "Your ride is
/// complete!", booked on, stars, the driver, feedback questions (the API
/// offers them; not in the design), a tip ($5 / $10 / $15 / Other) and
/// remarks; Submit, or Skip in the app bar. Opened from Active Ride or
/// Trip Details; either way it closes back there.
class RateDriverScreen extends StatelessWidget {
  const RateDriverScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'rate';
  static const String routeName = '${TripHistoryScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<RateDriverCubit>(param1: trip.id)),
      BlocProvider(create: (_) => getIt<RatingQuestionsCubit>()..load()),
    ],
    child: _RateDriverView(trip: trip),
  );
}

class _RateDriverView extends StatefulWidget {
  const _RateDriverView({required this.trip});

  final TripEntity trip;

  @override
  State<_RateDriverView> createState() => _RateDriverViewState();
}

class _RateDriverViewState extends State<_RateDriverView> {
  final _formKey = GlobalKey<FormState>();
  final _tipController = TextEditingController();
  final _tipFocus = FocusNode();
  final _remarksController = TextEditingController();
  final _remarksFocus = FocusNode();

  @override
  void dispose() {
    _tipController.dispose();
    _tipFocus.dispose();
    _remarksController.dispose();
    _remarksFocus.dispose();
    super.dispose();
  }

  void _onSent(BuildContext context, RateDriverState state) {
    if (state.apiStatus.isError) {
      if (state.errorMessage case final message?) {
        alertService.showErrorMessage(message);
      }
      return;
    }
    if (!state.apiStatus.isSuccess) return;
    // Skip needs no toast; a rating thanks the rider.
    if (!state.skipped) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kRatingSubmitted : message,
      );
    }
    context.pop();
  }

  void _submit(RateDriverCubit cubit) {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    cubit.submit(
      remarks: _remarksController.text,
      otherTip: num.tryParse(_tipController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<RateDriverCubit>();
    final driver = widget.trip.driver;
    return BlocListener<RateDriverCubit, RateDriverState>(
      listenWhen: (a, b) => a.apiStatus != b.apiStatus,
      listener: _onSent,
      child: AppScaffold(
        key: RatingWidgetKeys.page,
        appBar: AppAppBar(
          key: RatingWidgetKeys.appBar,
          title: l10n.kRateDriver,
          actions: [
            BlocSelector<RateDriverCubit, RateDriverState, bool>(
              selector: (state) => state.apiStatus.isLoading,
              builder: (context, sending) => AppTextLink(
                key: RatingWidgetKeys.skipLink,
                text: l10n.kSkip,
                onTap: sending ? null : cubit.skip,
              ),
            ),
          ],
        ),
        scrollable: true,
        // Locked (dimmed) while Skip is being sent.
        bottomAction: BlocSelector<RateDriverCubit, RateDriverState, bool>(
          selector: (state) => state.apiStatus.isLoading,
          builder: (context, sending) => AppButton.primary(
            key: RatingWidgetKeys.submitButton,
            label: l10n.kSubmit,
            isLoading: sending && !cubit.state.skipped,
            onPressed: sending ? null : () => _submit(cubit),
          ),
        ),
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CompleteCard(trip: widget.trip),
              if (driver != null) ...[
                AppSpacing.vGapLg,
                AppPersonHeader(
                  key: RatingWidgetKeys.driverHeader,
                  name: driver.fullName,
                  imageUrl: driver.profilePicUrl,
                  rating: driver.avgRating,
                ),
              ],
              const _QuestionChips(),
              // TODO(tips): hidden while tipping is off; kept for re-enabling.
              if (AppConstants.tipsEnabled) ...[
                AppSpacing.vGapLg,
                Text(l10n.kTipForDriver, style: context.text.titleMedium),
                AppSpacing.vGapSm,
                const _TipChips(),
                _OtherTipField(
                  controller: _tipController,
                  focusNode: _tipFocus,
                  nextFocusNode: _remarksFocus,
                ),
              ],
              AppSpacing.vGapLg,
              FieldTitle(l10n.kFeedbackTitle),
              CustomFormField(
                key: RatingWidgetKeys.remarksField,
                controller: _remarksController,
                focusNode: _remarksFocus,
                hintText: l10n.kFeedbackHint,
                maxLines: AppConstants.multilineFieldLines,
                borderRadius: AppRadius.inputMultiline,
                maxLength: AppConstants.ratingFeedbackMaxLength,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
              ),
              AppSpacing.vGapLg,
            ],
          ),
        ),
      ),
    );
  }
}

/// The gray card: badge, "Your ride is complete!", booked on, message and
/// the stars.
class _CompleteCard extends StatelessWidget {
  const _CompleteCard({required this.trip});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final colors = context.colors;
    final bookedAt = trip.createdAt;
    return AppSectionCard(
      padding: AppSpacing.allLg,
      child: Column(
        children: [
          AppSoftCircle(
            child: UniversalImage(
              path: Assets.svgs.ratingStar.path,
              width: AppSizes.iconXl,
              height: AppSizes.iconXl,
            ),
          ),
          AppSpacing.vGapLg,
          Text(
            l10n.kRideComplete,
            key: RatingWidgetKeys.titleText,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (bookedAt != null) ...[
            AppSpacing.vGapSm,
            Text(
              l10n.kBookedOnDate(context.pickupDateTime(bookedAt)),
              key: RatingWidgetKeys.bookedOnText,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          AppSpacing.vGapSm,
          Text(
            l10n.kRateDriverMessage,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGapLg,
          BlocSelector<RateDriverCubit, RateDriverState, int>(
            selector: (state) => state.rating,
            builder: (context, rating) => AppRatingBar(
              key: RatingWidgetKeys.ratingBar,
              value: rating,
              onChanged: context.read<RateDriverCubit>().setRating,
            ),
          ),
        ],
      ),
    );
  }
}

/// The feedback questions as chips; nothing while there are none.
class _QuestionChips extends StatelessWidget {
  const _QuestionChips();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RatingQuestionsCubit, List<RatingQuestion>>(
        builder: (context, questions) => questions.isEmpty
            ? const SizedBox.shrink()
            : BlocSelector<RateDriverCubit, RateDriverState, List<String>>(
                selector: (state) => state.questionIds,
                builder: (context, selected) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSpacing.vGapLg,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final q in questions)
                          AppChip(
                            key: RatingWidgetKeys.questionChip(q.id),
                            label: q.text,
                            selected: selected.contains(q.id),
                            onTap: () => context
                                .read<RateDriverCubit>()
                                .toggleQuestion(q.id),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
      );
}

/// $5 / $10 / $15 / Other in one row; tapping the chosen one removes the
/// tip.
class _TipChips extends StatelessWidget {
  const _TipChips();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<RateDriverCubit>();
    return BlocSelector<RateDriverCubit, RateDriverState, TipOption?>(
      selector: (state) => state.tip,
      builder: (context, tip) => Row(
        children: [
          for (final option in TipOption.values) ...[
            if (option != TipOption.values.first) AppSpacing.hGapSm,
            Expanded(
              child: AppChip(
                key: RatingWidgetKeys.tipChip(option.name),
                label: option.label(l10n),
                selected: tip == option,
                onTap: () => cubit.selectTip(option),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The tip amount the rider types, shown while "Other" is chosen.
class _OtherTipField extends StatelessWidget {
  const _OtherTipField({
    required this.controller,
    required this.focusNode,
    required this.nextFocusNode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode nextFocusNode;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<RateDriverCubit, RateDriverState, bool>(
        selector: (state) => state.tip == TipOption.other,
        builder: (context, other) => !other
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSpacing.vGapSm,
                  CustomFormField(
                    key: RatingWidgetKeys.tipAmountField,
                    controller: controller,
                    focusNode: focusNode,
                    nextFocusNode: nextFocusNode,
                    hintText: context.l10n.kTipAmount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    inputFormatters: const [AmountInputFormatter()],
                    validator: AppValidators.tipAmount,
                  ),
                ],
              ),
      );
}
