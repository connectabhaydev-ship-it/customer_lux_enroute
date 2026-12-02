import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/fake/fake_vehicle_options.dart';
import '../../domain/entities/vehicle_option.dart';
import 'choose_vehicle_state.dart';

/// Choose your Ride: the first vehicle starts selected.
// TODO(booking): load vehicles, fares and distance from the API; debug builds
// show FakeVehicleOptions until then.
// cache: off — a one-off step of the booking form; fares change per route
class ChooseVehicleCubit extends Cubit<ChooseVehicleState> {
  ChooseVehicleCubit({List<VehicleOption>? options, double? distanceKm})
    : super(
        _initial(
          options ?? (kDebugMode ? FakeVehicleOptions.options : const []),
          distanceKm ?? (kDebugMode ? FakeVehicleOptions.distanceKm : null),
        ),
      );

  static ChooseVehicleState _initial(
    List<VehicleOption> options,
    double? distanceKm,
  ) => ChooseVehicleState(
    options: options,
    distanceKm: distanceKm,
    selectedId: options.isEmpty ? null : options.first.id,
  );

  void select(String id) => emit(state.copyWith(selectedId: id));
}
