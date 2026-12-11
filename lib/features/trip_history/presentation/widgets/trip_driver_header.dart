import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../booking/domain/entities/booking_driver.dart';
import '../../../chat/presentation/args/chat_args.dart';
import '../../../chat/presentation/screens/chat_screen.dart';

/// The driver: photo, name, vehicle and plate, rating (Active Ride, Trip
/// Details). With [showActions] also the chat and call buttons (Active Ride).
/// Once the ride is over ([status] not live) the driver can't be contacted
/// and the plate is hidden: only photo, name, vehicle model and rating stay.
class TripDriverHeader extends StatelessWidget {
  const TripDriverHeader({
    required this.driver,
    required this.status,
    this.showActions = false,
    super.key,
  });

  final BookingDriver driver;

  /// Where the trip stands.
  final TripStatus status;
  final bool showActions;

  Future<void> _call(BuildContext context, String mobile) async {
    final message = context.l10n.kCouldNotCall;
    if (!await UrlLauncherUtils.open('tel:$mobile')) {
      alertService.showErrorMessage(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = status.isLive;
    final canContact = showActions && isLive;
    final vehicle = [
      ?driver.vehicleMakerType,
      if (isLive) ?driver.plate,
    ].join(' ${AppStrings.dotSeparator} ');
    return AppPersonHeader(
      name: driver.fullName,
      imageUrl: driver.profilePicUrl,
      rating: driver.avgRating,
      details: vehicle,
      actions: [
        if (driver.id case final driverId? when canContact)
          AppCircleButton(
            key: TripHistoryWidgetKeys.activeChatButton,
            icon: UniversalImage(path: Assets.svgs.message.path),
            semanticLabel: context.l10n.kChatWithDriver,
            onTap: () => context.push(
              ChatScreen.routeName,
              extra: ChatArgs(
                peerId: driverId,
                name: driver.fullName,
                subtitle: vehicle.isEmpty ? null : vehicle,
                imageUrl: driver.profilePicUrl,
              ),
            ),
          ),
        if (driver.mobile case final mobile?
            when canContact && mobile.isNotEmpty)
          AppCircleButton(
            key: TripHistoryWidgetKeys.activeCallButton,
            icon: UniversalImage(path: Assets.svgs.call.path),
            semanticLabel: context.l10n.kCallDriver,
            onTap: () => unawaited(_call(context, mobile)),
          ),
      ],
    );
  }
}
