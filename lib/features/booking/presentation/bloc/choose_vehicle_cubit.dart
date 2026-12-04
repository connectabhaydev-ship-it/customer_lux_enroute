import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../data/models/vehicle_option_model.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'choose_vehicle_state.dart';

/// Choose your Ride, offline-first: the cached vehicle catalogue shows at
/// once (with their fares being estimated), then the vehicle summary is
/// refreshed silently over it; only vehicles new in the refresh are
/// estimated again. Fares depend on the trip, so they are never cached.
class ChooseVehicleCubit extends HydratedCubit<ChooseVehicleState> {
  ChooseVehicleCubit({required BookingUseCase bookingUseCase})
    : _bookings = bookingUseCase,
      super(const ChooseVehicleState());

  final BookingUseCase _bookings;

  BookingDraft? _draft;

  /// Vehicles being (or already) estimated for this trip.
  final Set<String> _estimated = {};

  /// Shows the cached vehicles for [draft], then refreshes the catalogue
  /// (also the empty state's Retry).
  Future<void> load(BookingDraft draft) async {
    if (state.apiStatus.isLoading) return;
    if (_draft != draft) _estimated.clear();
    _draft = draft;
    _show(state.vehicles, draft);
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final cachedFares = _estimateMissing(draft);
    final result = await _bookings.getVehicles(draft);
    if (isClosed) return;
    result.fold(
      // Cached vehicles stay on screen; the error is only toasted.
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (vehicles) {
        emit(state.copyWith(vehicles: vehicles, apiStatus: ApiStatus.success));
        _show(vehicles, draft);
      },
    );
    await Future.wait([cachedFares, _estimateMissing(draft)]);
    if (!isClosed) emit(state.copyWith(estimating: false));
  }

  Future<void> retry() async {
    final draft = _draft;
    if (draft != null) await load(draft);
  }

  void select(String id) => emit(state.copyWith(selectedId: id));

  /// Continue on a vehicle whose fare couldn't be estimated: explains it
  /// (shown again on every tap) and estimates that vehicle again.
  Future<void> fareUnavailable() async {
    emit(state.copyWith(clearError: true));
    emit(state.copyWith(errorMessage: appL10n.kFareUnavailable));
    final (draft, id) = (_draft, state.selectedId);
    if (draft == null || id == null || state.estimating) return;
    emit(state.copyWith(estimating: true));
    await _estimate(draft, id);
    if (!isClosed) emit(state.copyWith(estimating: false));
  }

  /// The vehicles that offer [draft], keeping fares already estimated and
  /// the selection while it's still offered.
  void _show(List<VehicleOption> vehicles, BookingDraft draft) {
    final fares = {for (final o in state.options) o.id: o.estimate};
    final options = [
      for (final v in vehicles)
        if (v.offers(draft.type, hours: draft.bookedHours))
          v.withEstimate(fares[v.id]),
    ];
    final selected = state.selectedId;
    emit(
      state.copyWith(
        options: options,
        selectedId: options.any((o) => o.id == selected)
            ? selected
            : options.firstOrNull?.id,
      ),
    );
  }

  /// Estimates, in parallel, every shown vehicle not estimated yet.
  Future<void> _estimateMissing(BookingDraft draft) async {
    final ids = [
      for (final o in state.options)
        if (_estimated.add(o.id)) o.id,
    ];
    if (ids.isEmpty) return;
    emit(state.copyWith(estimating: true));
    await Future.wait([for (final id in ids) _estimate(draft, id)]);
  }

  /// Fills in one vehicle's fare; a failure leaves it empty ("--").
  Future<void> _estimate(BookingDraft draft, String vehicleId) async {
    final result = await _bookings.estimateFare(draft, vehicleId);
    if (isClosed || _draft != draft) return;
    result.fold(
      (e) => AppLogger.warning('Fare estimate failed', tag: _tag, error: e),
      (estimate) => emit(
        state.copyWith(
          options: [
            for (final o in state.options)
              o.id == vehicleId ? o.withEstimate(estimate) : o,
          ],
        ),
      ),
    );
  }

  /// Restores the catalogue only (no fares, statuses or selection).
  @override
  ChooseVehicleState? fromJson(Map<String, dynamic> json) {
    try {
      final list = json['vehicles'] as List;
      return ChooseVehicleState(
        vehicles: [
          for (final item in list)
            VehicleOptionModel.fromJson(Map<String, dynamic>.from(item as Map)),
        ],
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(ChooseVehicleState state) => {
    'vehicles': [
      for (final v in state.vehicles) VehicleOptionModel.fromEntity(v).toJson(),
    ],
  };

  static const String _tag = 'Booking';
}
