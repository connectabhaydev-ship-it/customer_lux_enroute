import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/hourly_settings.dart';

/// Hourly settings for the booking form, cached with the number of opens
/// since they were last fetched.
@immutable
class HourlySettingsState extends Equatable {
  const HourlySettingsState({
    this.settings,
    this.opensSinceFetch = 0,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  /// Null until fetched once (then restored from the cache).
  final HourlySettings? settings;

  /// Booking-screen opens since [settings] were fetched.
  final int opensSinceFetch;

  final ApiStatus apiStatus;

  /// Shown as a toast; cleared before each fetch so a repeat still shows.
  final String? errorMessage;

  HourlySettingsState copyWith({
    HourlySettings? settings,
    int? opensSinceFetch,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => HourlySettingsState(
    settings: settings ?? this.settings,
    opensSinceFetch: opensSinceFetch ?? this.opensSinceFetch,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    settings,
    opensSinceFetch,
    apiStatus,
    errorMessage,
  ];
}
