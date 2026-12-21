import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../../core/services/maps_service/place_suggestion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../args/choose_location_args.dart';
import '../bloc/choose_location_cubit.dart';
import '../bloc/choose_location_state.dart';
import '../widgets/recent_destinations.dart';
import 'booking_request_screen.dart';
import 'choose_on_map_screen.dart';

/// Choose Locations: pickup → drop-off fields (each with a map icon that
/// opens the pin picker),
/// then search suggestions while typing, recent destinations otherwise.
/// Pops with [ChosenLocations] as soon as every needed place is chosen.
class ChooseLocationScreen extends StatelessWidget {
  const ChooseLocationScreen({required this.args, super.key});

  final ChooseLocationArgs args;

  static const String path = 'location';
  static const String routeName = '${BookingRequestScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ChooseLocationCubit>();
        unawaited(cubit.start(pickup: args.pickup, dropOff: args.dropOff));
        return cubit;
      },
      child: _ChooseLocationView(args: args),
    );
  }
}

class _ChooseLocationView extends StatefulWidget {
  const _ChooseLocationView({required this.args});

  final ChooseLocationArgs args;

  @override
  State<_ChooseLocationView> createState() => _ChooseLocationViewState();
}

class _ChooseLocationViewState extends State<_ChooseLocationView> {
  late final _pickupController = TextEditingController(
    text: widget.args.pickup?.label,
  );
  late final _dropOffController = TextEditingController(
    text: widget.args.dropOff?.label,
  );
  final _pickupFocus = FocusNode();
  final _dropOffFocus = FocusNode();

  /// The field a search result or map pick goes into (last focused).
  late final _active = ValueNotifier<LocationField>(
    _withDropOff ? widget.args.focus : LocationField.pickup,
  );

  bool get _withDropOff => widget.args.withDropOff;

  @override
  void initState() {
    super.initState();
    _pickupFocus.addListener(_trackFocus);
    _dropOffFocus.addListener(_trackFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusOf(_active.value).requestFocus();
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropOffController.dispose();
    _pickupFocus.dispose();
    _dropOffFocus.dispose();
    _active.dispose();
    super.dispose();
  }

  void _trackFocus() {
    if (_pickupFocus.hasFocus) _active.value = LocationField.pickup;
    if (_dropOffFocus.hasFocus) _active.value = LocationField.dropOff;
  }

  FocusNode _focusOf(LocationField field) =>
      field.isPickup ? _pickupFocus : _dropOffFocus;

  TextEditingController _controllerOf(LocationField field) =>
      field.isPickup ? _pickupController : _dropOffController;

  void _onChanged(LocationField field, String text) {
    final cubit = context.read<ChooseLocationCubit>();
    cubit.query(field, text, near: cubit.state.pickup?.point);
  }

  /// Puts [place] in the active field, then returns if every place is set,
  /// else moves on to the empty one.
  void _choose(PlaceAddress place) {
    final cubit = context.read<ChooseLocationCubit>();
    final field = _active.value;
    _controllerOf(field).text = place.label;
    cubit.setPlace(field, place);
    final (pickup, dropOff) = (cubit.state.pickup, cubit.state.dropOff);
    if (pickup != null && (!_withDropOff || dropOff != null)) {
      Navigator.of(context)
          .pop(ChosenLocations(pickup: pickup, dropOff: dropOff));
    } else {
      _focusOf(pickup == null ? LocationField.pickup : LocationField.dropOff)
          .requestFocus();
    }
  }

  Future<void> _chooseSuggestion(PlaceSuggestion suggestion) async {
    final place = await context.read<ChooseLocationCubit>().resolve(suggestion);
    if (!mounted) return;
    if (place == null) {
      alertService.showErrorMessage(context.l10n.kSomethingWentWrong);
      return;
    }
    _choose(place);
  }

  FieldIcon _mapIcon(LocationField field) => FieldIcon.trailing(
    Assets.images.selectLocation.path,
    key: field.isPickup
        ? BookingWidgetKeys.chooseLocationPickupMapIcon
        : BookingWidgetKeys.chooseLocationDropOffMapIcon,
    semanticLabel: context.l10n.kSelectOnMap,
    tint: false,
    onTap: () => _chooseOnMap(field),
  );

  /// Clear badge (shown while [field] has text) followed by the map icon.
  /// The map icon keeps the field's minimum suffix slot, so it doesn't move
  /// or shrink its touch area when the badge appears.
  Widget _suffix(LocationField field) {
    final controller = _controllerOf(field);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, mapIcon) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value.text.isNotEmpty)
            _ClearBadge(
              key: field.isPickup
                  ? BookingWidgetKeys.chooseLocationPickupClearIcon
                  : BookingWidgetKeys.chooseLocationDropOffClearIcon,
              onTap: () => _clear(field),
            ),
          mapIcon!,
        ],
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: AppSizes.minTouchTarget),
        child: _mapIcon(field),
      ),
    );
  }

  /// Empties [field] (and its chosen place) and keeps typing there.
  void _clear(LocationField field) {
    _controllerOf(field).clear();
    _onChanged(field, '');
    _focusOf(field).requestFocus();
  }

  /// Opens the pin picker for [field]; the pick goes into that field.
  Future<void> _chooseOnMap(LocationField field) async {
    final state = context.read<ChooseLocationCubit>().state;
    _active.value = field;
    context.unfocus();
    final place = await context.push<PlaceAddress>(
      ChooseOnMapScreen.routeName,
      extra: ChooseOnMapArgs(
        field: field,
        initial:
            (field.isPickup ? state.pickup : state.dropOff)?.point ??
            state.pickup?.point,
      ),
    );
    if (place != null && mounted) _choose(place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: BookingWidgetKeys.chooseLocationPage,
      appBar: AppAppBar(title: l10n.kChooseLocations),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StopRow(
            isPickup: true,
            isLast: !_withDropOff,
            child: CustomFormField(
              key: BookingWidgetKeys.chooseLocationPickupField,
              controller: _pickupController,
              focusNode: _pickupFocus,
              nextFocusNode: _withDropOff ? _dropOffFocus : null,
              hintText: LocationField.pickup.hint(l10n),
              textInputAction: _withDropOff
                  ? TextInputAction.next
                  : TextInputAction.search,
              onChanged: (text) => _onChanged(LocationField.pickup, text),
              suffix: _suffix(LocationField.pickup),
            ),
          ),
          if (_withDropOff) ...[
            const _StopGap(),
            _StopRow(
              isPickup: false,
              isLast: true,
              child: CustomFormField(
                key: BookingWidgetKeys.chooseLocationDropOffField,
                controller: _dropOffController,
                focusNode: _dropOffFocus,
                hintText: LocationField.dropOff.hint(l10n),
                textInputAction: TextInputAction.search,
                onChanged: (text) => _onChanged(LocationField.dropOff, text),
                suffix: _suffix(LocationField.dropOff),
              ),
            ),
          ],
          AppSpacing.vGapLg,
          BlocBuilder<ChooseLocationCubit, ChooseLocationState>(
            // Different widget types, so the switcher cross-fades them.
            builder: (context, state) => AppAnimatedSwitcher(
              child: state.searching
                  ? _Suggestions(state: state, onTap: _chooseSuggestion)
                  : RecentDestinations(
                      places: state.recent,
                      titleKey: BookingWidgetKeys.recentDestinationsText,
                      tileKey: (place) =>
                          BookingWidgetKeys.recentDestinationTile(
                            place.placeId ?? place.label,
                          ),
                      onTap: _choose,
                      onLongPress: (place) {
                        final cubit = context.read<ChooseLocationCubit>();
                        confirmRemoveRecentDestination(
                          context,
                          onRemove: () => cubit.removeRecent(place),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A field with its route dot on the left; the dashed line runs on to the
/// next stop unless [isLast].
class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.isPickup,
    required this.isLast,
    required this.child,
  });

  final bool isPickup;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.iconMd,
            child: Column(
              children: [
                Expanded(
                  child: isPickup ? const SizedBox() : const RouteDashedLine(),
                ),
                RouteDot(isPickup: isPickup),
                Expanded(
                  child: isLast ? const SizedBox() : const RouteDashedLine(),
                ),
              ],
            ),
          ),
          AppSpacing.hGapSm,
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Gap between two stop rows, with the dashed line carried through it.
/// Filled round badge with a cross that empties a field.
class _ClearBadge extends StatelessWidget {
  const _ClearBadge({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableContainer(
      onTap: onTap,
      tooltip: context.l10n.kClearText,
      // Fills the field's height so the whole strip is tappable.
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
        child: Center(
          widthFactor: 1,
          child: Container(
            width: AppSizes.fieldClearBadge,
            height: AppSizes.fieldClearBadge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.onSurfaceVariant.withValues(
                alpha: AppOpacity.halfEmphasis,
              ),
            ),
            child: UniversalImage(
              path: Assets.svgs.cross.path,
              width: AppSizes.fieldClearGlyph,
              height: AppSizes.fieldClearGlyph,
              color: colors.surface,
            ),
          ),
        ),
      ),
    );
  }
}

class _StopGap extends StatelessWidget {
  const _StopGap();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      SizedBox(
        width: AppSizes.iconMd,
        height: AppSpacing.smd,
        child: RouteDashedLine(),
      ),
    ],
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.state, required this.onTap});

  final ChooseLocationState state;
  final ValueChanged<PlaceSuggestion> onTap;

  @override
  Widget build(BuildContext context) {
    if (state.searchStatus.isLoading && state.suggestions.isEmpty) {
      return const AppLoadingIndicator();
    }
    // Compact rows like recent destinations, but the full address shows so
    // similar places can be told apart.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final suggestion in state.suggestions) ...[
          AppTile(
            key: BookingWidgetKeys.placeSuggestionTile(suggestion.placeId),
            leading: UniversalImage(path: Assets.svgs.locationPin.path),
            leadingSize: AppSizes.iconSm,
            title: suggestion.title,
            subtitle: suggestion.subtitle,
            subtitleMaxLines: null,
            padding: AppTile.compactPadding,
            minHeight: AppSizes.buttonHeight,
            onTap: () => onTap(suggestion),
          ),
          AppSpacing.vGapSm,
        ],
      ],
    );
  }
}
