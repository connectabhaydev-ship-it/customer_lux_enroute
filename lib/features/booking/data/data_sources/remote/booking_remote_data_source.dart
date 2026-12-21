import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/booking_draft.dart';
import '../../../domain/entities/create_booking_params.dart';
import '../../models/booking_model.dart';
import '../../models/booking_window_model.dart';
import '../../models/cancellation_quote_model.dart';
import '../../models/fare_estimate_model.dart';
import '../../models/hourly_settings_model.dart';
import '../../models/request/booking_request_model.dart';
import '../../models/vehicle_option_model.dart';

/// Bookings API. Calls return the server's readable message (`''` for a
/// plain "Success") where the screen shows one.
abstract class BookingRemoteDataSource {
  Future<BookingWindowModel> getBookingWindow();
  Future<HourlySettingsModel> getHourlySettings();
  Future<List<VehicleOptionModel>> getVehicles(BookingDraft draft);
  Future<FareEstimateModel> estimateFare(BookingDraft draft, String vehicleId);
  Future<({BookingModel booking, String message})> createBooking(
    CreateBookingParams params,
  );
  Future<({List<BookingModel> bookings, int totalCount})> getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  });
  Future<BookingModel> getBooking(String bookingId);
  Future<CancellationQuoteModel> getCancellationQuote(String bookingId);
  Future<({BookingModel booking, String message})> cancelBooking(
    String bookingId,
  );
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  BookingRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/booking/valid/time/range` (public).
  @override
  Future<BookingWindowModel> getBookingWindow() async =>
      BookingWindowModel.fromJson(
        _data(await _api.getApiService(url: ApiEndpoints.bookingTimeRange)),
      );

  /// `GET /api/settings/hourly` (token optional; no `vehicleId`: the
  /// lowest minimum among active hourly vehicles).
  @override
  Future<HourlySettingsModel> getHourlySettings() async =>
      HourlySettingsModel.fromJson(
        _data(await _api.getApiService(url: ApiEndpoints.hourlySettings)),
      );

  /// `POST /api/vehicle/summary` → `data.vehicleList[]`.
  @override
  Future<List<VehicleOptionModel>> getVehicles(BookingDraft draft) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.vehicleSummary,
      body: BookingRequestModel.summary(draft),
    );
    final list = _data(json)['vehicleList'];
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) VehicleOptionModel.fromJson(item),
    ];
  }

  /// `POST /api/booking/calculate/estimated/amount` →
  /// `data.estimates`.
  @override
  Future<FareEstimateModel> estimateFare(
    BookingDraft draft,
    String vehicleId,
  ) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.estimateFare,
      body: BookingRequestModel.estimate(draft, vehicleId),
    );
    final estimates = JsonUtils.toMap(_data(json)['estimates']);
    final estimate = estimates == null
        ? null
        : FareEstimateModel.fromJson(estimates);
    if (estimate == null) throw DataFormatException(appL10n.kErrorDataFormat);
    return estimate;
  }

  /// `POST /api/booking` → `data.booking`.
  @override
  Future<({BookingModel booking, String message})> createBooking(
    CreateBookingParams params,
  ) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.bookings,
      body: BookingRequestModel.create(params),
    );
    final data = _data(json);
    final booking = data['booking'];
    if (booking is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kErrorDataFormat);
    }
    return (
      booking: BookingModel.fromJson(booking),
      message: ApiMessage.readable(json),
    );
  }

  /// `GET /api/booking?time=&offset=&limit=[&sortBy=&sortOrder=]` →
  /// `data.{totalCount, bookingList[]}`; the rider's own bookings (scoped by
  /// the token). Without [sortBy] the server's default order is kept.
  @override
  Future<({List<BookingModel> bookings, int totalCount})> getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) async {
    final data = _data(
      await _api.getApiService(
        url: ApiEndpoints.bookings,
        queryParams: {
          'time': time.apiKey,
          'offset': offset,
          'limit': limit,
          'sortBy': ?sortBy?.apiKey,
          'sortOrder': ?sortOrder?.apiKey,
        },
      ),
    );
    final bookings = [
      for (final item in JsonUtils.toMapList(data['bookingList']))
        BookingModel.fromJson(item),
    ];
    return (
      bookings: bookings,
      totalCount: JsonUtils.toInt(data['totalCount']) ?? bookings.length,
    );
  }

  /// `GET /api/booking?bookingId=` → `data.bookingList[0]`: one booking (the
  /// list endpoint's single-booking filter). [NotFoundException] when the
  /// list is empty (not the rider's booking, or gone).
  @override
  Future<BookingModel> getBooking(String bookingId) async {
    final data = _data(
      await _api.getApiService(
        url: ApiEndpoints.bookings,
        queryParams: {'bookingId': bookingId},
      ),
    );
    final list = JsonUtils.toMapList(data['bookingList']);
    if (list.isEmpty) throw const NotFoundException();
    return BookingModel.fromJson(list.first);
  }

  /// `GET /api/booking/cancel?bookingId=`. No response sample yet: the
  /// preview is read from `data`, or from the envelope itself when there is
  /// no `data` object.
  @override
  Future<CancellationQuoteModel> getCancellationQuote(String bookingId) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.cancelBooking,
      queryParams: {'bookingId': bookingId},
    );
    final data = _data(json);
    return CancellationQuoteModel.fromJson(
      data.isEmpty && json is Map<String, dynamic> ? json : data,
      fallbackMessage: ApiMessage.readable(json),
    );
  }

  /// `POST /api/booking/cancel` `{ bookingId }` → `data`: the cancelled
  /// booking. The role comes from the token and `deductCharges` is
  /// admin-only, so neither is sent.
  @override
  Future<({BookingModel booking, String message})> cancelBooking(
    String bookingId,
  ) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.cancelBooking,
      body: {'bookingId': bookingId},
    );
    final data = _data(json);
    if (data.isEmpty) throw DataFormatException(appL10n.kErrorDataFormat);
    return (
      booking: BookingModel.fromJson(data),
      message: ApiMessage.readable(json),
    );
  }

  static Map<String, dynamic> _data(Object? json) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    return data is Map<String, dynamic> ? data : const {};
  }
}
