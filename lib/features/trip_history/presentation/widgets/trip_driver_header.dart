import 'dart:async';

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
import '../../../chat/presentation/widgets/peer_chat_button.dart';

/// The driver: photo, name, vehicle and plate, rating (Active Ride, Trip
/// Details). With [showActions] also the chat and call buttons, keyed per
/// screen by [chatKey] / [callKey]. Once the ride is over ([status] not live) the driver can't be contacted;
/// the vehicle and plate stay, so the rider can still identify the car.
/// The chat button shows the driver's unread messages ([PeerChatButton]).
class TripDriverHeader extends StatelessWidget {
  const TripDriverHeader({
    required this.driver,
    required this.status,
    this.showActions = false,
    this.chatKey = TripHistoryWidgetKeys.activeChatButton,
    this.callKey = TripHistoryWidgetKeys.activeCallButton,
    this.chatBadgeKey = TripHistoryWidgetKeys.activeChatUnreadBadge,
    super.key,
  });

  final BookingDriver driver;

  /// Where the trip stands.
  final TripStatus status;
  final bool showActions;

  /// Widget keys of the chat and call buttons (Appium); Active Ride's by
  /// default.
  final Key chatKey;
  final Key callKey;

  /// Widget key of the chat button's unread badge (Appium).
  final Key chatBadgeKey;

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
      ?driver.plate,
    ].join(' ${AppStrings.dotSeparator} ');
    return AppPersonHeader(
      name: driver.fullName,
      imageUrl: driver.profilePicUrl,
      rating: driver.avgRating,
      details: vehicle,
      actions: [
        if (driver.id case final driverId? when canContact)
          PeerChatButton(
            key: chatKey,
            badgeKey: chatBadgeKey,
            semanticLabel: context.l10n.kChatWithDriver,
            args: ChatArgs(
              peerId: driverId,
              name: driver.fullName,
              subtitle: vehicle.isEmpty ? null : vehicle,
              imageUrl: driver.profilePicUrl,
            ),
          ),
        if (driver.mobile case final mobile?
            when canContact && mobile.isNotEmpty)
          AppCircleButton(
            key: callKey,
            icon: UniversalImage(path: Assets.svgs.call.path),
            semanticLabel: context.l10n.kCallDriver,
            onTap: () => unawaited(_call(context, mobile)),
          ),
      ],
    );
  }
}
