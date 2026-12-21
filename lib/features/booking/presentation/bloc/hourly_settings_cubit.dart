import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/network/network.dart';
import '../../data/models/hourly_settings_model.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'hourly_settings_state.dart';

/// Admin's hourly booking settings (hours offered, miles per hour) for the
/// booking form. Cached: fetched at once when there's no cache, otherwise
/// refreshed silently on every [AppConstants.hourlySettingsRefreshEvery]th
/// open.
class HourlySettingsCubit extends HydratedCubit<HourlySettingsState> {
  HourlySettingsCubit({required BookingUseCase bookingUseCase})
    : _bookings = bookingUseCase,
      super(const HourlySettingsState());

  final BookingUseCase _bookings;

  /// Called each time the booking screen opens.
  Future<void> open() async {
    if (state.settings == null) return fetch();
    final opens = state.opensSinceFetch + 1;
    if (opens >= AppConstants.hourlySettingsRefreshEvery) return fetch();
    emit(state.copyWith(opensSinceFetch: opens));
  }

  /// Fetches the settings; cached ones stay on screen meanwhile and on a
  /// failure (the error is only toasted).
  Future<void> fetch() async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await _bookings.getHourlySettings();
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          // A silent background refresh fails quietly over cached data.
          errorMessage: state.settings != null || e is RequestCancelledException
              ? null
              : e.toString(),
        ),
      ),
      (settings) => emit(
        state.copyWith(
          settings: settings,
          opensSinceFetch: 0,
          apiStatus: ApiStatus.success,
        ),
      ),
    );
  }

  @override
  HourlySettingsState? fromJson(Map<String, dynamic> json) {
    try {
      final settings = json['settings'];
      return HourlySettingsState(
        settings: settings is Map<String, dynamic>
            ? HourlySettingsModel.fromJson(settings)
            : null,
        opensSinceFetch: json['opensSinceFetch'] as int? ?? 0,
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(HourlySettingsState state) => {
    if (state.settings case final s?)
      'settings': HourlySettingsModel.fromEntity(s).toJson(),
    'opensSinceFetch': state.opensSinceFetch,
  };
}
