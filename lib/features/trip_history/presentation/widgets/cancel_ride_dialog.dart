import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// "Cancel Ride — Are you sure you want to cancel this ride?" with a red
/// "Yes, Cancel" (design: Cancel Ride dialog). True when the rider confirms.
Future<bool> confirmCancelRide(BuildContext context) {
  final l10n = context.l10n;
  return AppDialog.show(
    context,
    icon: UniversalImage(path: Assets.svgs.cross.path),
    title: l10n.kCancelRide,
    message: l10n.kCancelRideMessage,
    confirmLabel: l10n.kYesCancel,
  );
}
