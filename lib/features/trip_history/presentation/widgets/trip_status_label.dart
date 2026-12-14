import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Dot + text for a [TripStatus] (design: gray "Driver pending", blue
/// "Driver assigned", green "Completed", red "Cancelled"), followed by an
/// "Overdue" chip when [overdue].
class TripStatusLabel extends StatelessWidget {
  const TripStatusLabel({
    required this.status,
    this.style,
    this.overdue = false,
    this.overdueKey,
    super.key,
  });

  final TripStatus status;

  /// Text style before the status colour; defaults to the label style.
  final TextStyle? style;

  /// The ride is still not started 15+ minutes after pickup
  /// (`TripEntity.showsOverdue`).
  final bool overdue;

  /// Key of the "Overdue" chip (Appium).
  final Key? overdueKey;

  @override
  Widget build(BuildContext context) {
    final label = AppStatusLabel(
      text: status.label(context.l10n),
      tone: status.tone,
      style: style,
    );
    if (!overdue) return label;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        label,
        AppToneBadge(
          key: overdueKey,
          label: context.l10n.kOverdue,
          tone: AppTone.warning,
        ),
      ],
    );
  }
}
