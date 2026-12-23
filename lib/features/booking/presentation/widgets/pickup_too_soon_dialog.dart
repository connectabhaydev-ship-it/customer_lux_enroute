import 'package:material_ui/material_ui.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';

/// The pickup "Alert" dialog: the pickup is inside the minimum lead
/// time ([minLeadTime]). The number in the message and Call both call the
/// support line (`SUPPORT_PHONE`)
/// to book it by phone; without one, only closes.
Future<void> showPickupTooSoonDialog(
  BuildContext context, {
  required Duration minLeadTime,
}) {
  final l10n = context.l10n;
  final phone = EnvironmentConfig.instance.supportPhone;
  final hours = (minLeadTime.inMinutes / Duration.minutesPerHour).ceil();
  final hasPhone = phone.isNotEmpty;
  Future<void> call() async {
    if (!await UrlLauncherUtils.open('tel:$phone')) {
      alertService.showErrorMessage(l10n.kCouldNotCall);
    }
  }

  return AppDialog.show(
    context,
    key: BookingWidgetKeys.pickupDateTimeTooSoonDialog,
    icon: UniversalImage(path: Assets.svgs.clock.path),
    tone: AppDialogTone.neutral,
    title: l10n.kPickupTooSoonTitle,
    message: hasPhone
        ? l10n.kPickupTooSoonMessage(hours, phone)
        : l10n.kPickupTooSoonNoPhoneMessage(hours),
    messageLink: hasPhone ? phone : null,
    onMessageLink: hasPhone ? call : null,
    confirmLabel: hasPhone ? l10n.kCall : l10n.kOk,
    cancelLabel: hasPhone ? l10n.kCancel : null,
    onConfirm: hasPhone ? call : null,
  );
}
