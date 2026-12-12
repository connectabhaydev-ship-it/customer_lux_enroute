import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../args/choose_location_args.dart';
import '../bloc/choose_on_map_cubit.dart';
import '../bloc/choose_on_map_state.dart';
import 'choose_location_screen.dart';

/// Choose on map: the pin stays in the centre and the customer moves the
/// map under it; the address at the pin shows below. Pops with the
/// [PlaceAddress]; "Change" goes back to search.
class ChooseOnMapScreen extends StatelessWidget {
  const ChooseOnMapScreen({required this.args, super.key});

  final ChooseOnMapArgs args;

  static const String path = 'map';
  static const String routeName = '${ChooseLocationScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChooseOnMapCubit>()..start(args.initial),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // Map behind the status bar: dark icons, set here so a
        // previous screen's light style doesn't stick.
        value: AppSystemUi.dark,
        child: Scaffold(
          key: BookingWidgetKeys.chooseOnMapPage,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: _PinMap()),
              _PlacePanel(field: args.field),
            ],
          ),
        ),
      ),
    );
  }
}

/// Map with the fixed centre pin and the back button.
class _PinMap extends StatelessWidget {
  const _PinMap();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChooseOnMapCubit>();
    final start = context.select((ChooseOnMapCubit c) => c.state.start);
    return Stack(
      children: [
        Positioned.fill(
          child: start == null
              ? const AppLoadingIndicator.page()
              : AppMap(
                  key: BookingWidgetKeys.chooseOnMapMap,
                  initialTarget: start,
                  onCameraMoveStarted: cubit.cameraMoveStarted,
                  onCameraIdle: cubit.cameraIdle,
                  onFocus: cubit.myLocation,
                ),
        ),
        // The pin's tip sits on the map centre.
        IgnorePointer(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.mapMarker),
              child: SizedBox.square(
                key: BookingWidgetKeys.chooseOnMapPin,
                dimension: AppSizes.mapMarker,
                child: UniversalImage(path: Assets.images.locationMarker.path),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: AppSpacing.screenHorizontal,
          bottom: AppSpacing.lg,
          child: AppCircleButton.back(
            key: BookingWidgetKeys.chooseOnMapBackButton,
            onTap: () => context.pop(),
          ),
        ),
      ],
    );
  }
}

/// "Select your location", Change, the address card and the select button.
class _PlacePanel extends StatelessWidget {
  const _PlacePanel({required this.field});

  final LocationField field;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        top: false,
        child: BlocBuilder<ChooseOnMapCubit, ChooseOnMapState>(
          builder: (context, state) {
            final place = state.place;
            final loading = state.apiStatus.isLoading || state.start == null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSpacing.vGapLg,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.kSelectYourLocation,
                        key: BookingWidgetKeys.chooseOnMapTitleText,
                        style: context.text.titleLarge,
                      ),
                    ),
                    AppSpacing.hGapMd,
                    AppButton.secondary(
                      key: BookingWidgetKeys.chooseOnMapChangeButton,
                      label: l10n.kChange,
                      expand: false,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
                AppSpacing.vGapMd,
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: AppRadius.tripCard,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The empty text is one title line high at any text
                      // scale, so the dot centres on the name's first line.
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ExcludeSemantics(
                            child: Text('', style: context.text.titleMedium),
                          ),
                          RouteDot(isPickup: field.isPickup),
                        ],
                      ),
                      AppSpacing.hGapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place?.name ??
                                  (loading
                                      ? l10n.kSelectYourLocation
                                      : l10n.kAddressNotFound),
                              key: BookingWidgetKeys.chooseOnMapPlaceNameText,
                              style: context.text.titleMedium,
                            ),
                            if (place != null && place.address.isNotEmpty) ...[
                              AppSpacing.vGapXxs,
                              Text(
                                place.address,
                                key: BookingWidgetKeys.chooseOnMapAddressText,
                                style: context.text.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ).withPadding(AppSpacing.card),
                ).skeletonize(loading: loading),
                AppSpacing.vGapLg,
                AppButton.primary(
                  key: BookingWidgetKeys.chooseOnMapConfirmButton,
                  label: field.selectLabel(l10n),
                  onPressed: place == null || loading
                      ? null
                      : () => context.pop(place),
                ),
                AppSpacing.vGapMd,
              ],
            ).withPadding(AppSpacing.screen);
          },
        ),
      ),
    );
  }
}
