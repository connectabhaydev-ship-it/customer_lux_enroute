import 'package:material_ui/material_ui.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Dot + text for a [TripStatus] (design: gray "Driver pending", blue
/// "Driver assigned", green "Completed", red "Cancelled").
class TripStatusLabel extends StatelessWidget {
  const TripStatusLabel({required this.status, this.style, super.key});

  final TripStatus status;

  /// Text style before the status colour; defaults to the label style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AppStatusLabel(
      text: status.label(context.l10n),
      tone: status.tone,
      style: style,
    );
  }
}
