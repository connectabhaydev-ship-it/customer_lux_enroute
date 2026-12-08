import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';

/// The trip's [RouteCard]. White inside a trip card ([onCard]), light gray on
/// its own (trip details). On a card each address stops after two lines.
class TripRouteBox extends StatelessWidget {
  const TripRouteBox({required this.trip, this.onCard = false, super.key});

  final TripEntity trip;
  final bool onCard;

  @override
  Widget build(BuildContext context) => RouteCard(
    pickup: trip.pickupAddress,
    dropOff: trip.dropOffAddress,
    onCard: onCard,
    addressMaxLines: onCard ? AppConstants.addressPreviewMaxLines : null,
  );
}
