import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/repositories/auth_repository.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/logout/logout_cubit.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/reset_password/reset_password_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/sign_up/sign_up_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/social_phone/social_phone_cubit.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/social_sign_in/social_sign_in_cubit.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/verify_otp/verify_otp_bloc.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/ride_summary_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/booking_request_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_location_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_on_map_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_vehicle_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/hourly_settings_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/pickup_date_time_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_estimate_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_summary_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_trip_cubit.dart';
import 'package:customer_lux_enroute/features/chat/domain/entities/peer_unread_count.dart';
import 'package:customer_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:customer_lux_enroute/features/chat/presentation/bloc/peer_unread/peer_unread_cubit.dart';
import 'package:customer_lux_enroute/features/chat/presentation/bloc/unread_chats/unread_chats_cubit.dart';
import 'package:customer_lux_enroute/features/home/presentation/bloc/home_cubit.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/add_card_param.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/add_card_result.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/profile_update_result.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/update_profile_param.dart';
import 'package:customer_lux_enroute/features/profile/domain/repositories/card_repository.dart';
import 'package:customer_lux_enroute/features/profile/domain/repositories/profile_repository.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/profile_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/add_card/add_card_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/change_contact/change_contact_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/change_password/change_password_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/delete_account/delete_account_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/cancel_trip_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/driver_location_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_details_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_cubit.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:dartz/dartz.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_booking_repository.dart';
import 'fake_booking_updates_repository.dart';
import 'fake_chat_repository.dart';
import 'fake_env_values.dart';
import 'fake_map_services.dart';
import 'fake_ride_tracking_repository.dart';
import 'in_memory_hydrated_storage.dart';

/// In-memory saved cards; records adds, defaults and deletes. Set [failure]
/// to make every call fail with it.
class FakeCardRepository implements CardRepository {
  FakeCardRepository([List<PaymentMethodEntity> cards = const []])
    : cards = [...cards];

  final List<PaymentMethodEntity> cards;
  final List<AddCardParams> added = [];
  final List<String> deleted = [];
  final List<String> defaults = [];
  final List<String> unsetDefaults = [];
  Exception? failure;
  int loads = 0;
  int refreshes = 0;

  /// Cards already in memory; null makes screens load with [getCards].
  @override
  List<PaymentMethodEntity>? storedCards;

  @override
  Future<void> warmUp() async {}

  Future<Either<Exception, T>> _run<T>(T Function() value) async {
    final error = failure;
    return error == null ? Right(value()) : Left(error);
  }

  @override
  Future<Either<Exception, List<PaymentMethodEntity>>> getCards({
    bool refresh = false,
  }) {
    loads++;
    if (refresh) refreshes++;
    return _run(() => List.unmodifiable(cards));
  }

  @override
  Future<Either<Exception, AddCardResult>> addCard(AddCardParams params) =>
      _run(() {
        added.add(params);
        return const AddCardResult(card: null, message: '');
      });

  @override
  Future<Either<Exception, String>> setDefaultCard(
    String cardId, {
    required bool isDefault,
  }) => _run(() {
    (isDefault ? defaults : unsetDefaults).add(cardId);
    return '';
  });

  @override
  Future<Either<Exception, String>> deleteCard(String cardId) => _run(() {
    deleted.add(cardId);
    cards.removeWhere((c) => c.id == cardId);
    return '';
  });
}

/// Records calls; any repository method not overridden throws (unexpected call).
/// Returns the session user from [RecordingAuthRepository], with no network.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._auth);

  final RecordingAuthRepository _auth;

  int calls = 0;

  @override
  Future<Either<Exception, UserEntity>> getProfile() async {
    calls++;
    return Right(_auth.currentUser!);
  }

  final List<UpdateProfileParams> updates = [];

  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) async {
    updates.add(params);
    final user = await _auth.updateCurrentUser(
      UserEntity(
        id: '',
        fullName: params.fullName ?? '',
        email: params.email ?? '',
        phone: params.mobile,
      ),
    );
    return Right(ProfileUpdateResult(user: user!, message: ''));
  }

  final List<String> photoPaths = [];

  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) async {
    photoPaths.add(filePath);
    final current = _auth.currentUser!;
    final user = await _auth.updateCurrentUser(
      UserEntity(
        id: current.id,
        fullName: current.fullName,
        email: current.email,
        profilePic: 'https://x.co/$filePath',
      ),
    );
    return Right(ProfileUpdateResult(user: user!, message: ''));
  }
}

class RecordingAuthRepository implements AuthRepository {
  final List<String> calls = [];

  @override
  UserEntity? currentUser = const UserEntity(
    id: '1',
    fullName: 'Test User',
    email: 'test@example.com',
  );

  @override
  Future<UserEntity?> updateCurrentUser(UserEntity user) async {
    calls.add('updateCurrentUser');
    return currentUser = currentUser?.mergedWith(user);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName.toString());
    return super.noSuchMethod(invocation);
  }
}

/// [RecordingAuthRepository] whose OTP calls succeed (send → message,
/// verify → token) and are recorded in [otpCalls].
class OtpAuthRepository extends RecordingAuthRepository {
  final List<Object> otpCalls = [];

  /// Contact changes that passed the availability check.
  final List<ResendOtpParams> availabilityChecks = [];

  @override
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  ) {
    availabilityChecks.add(params);
    return resendOtp(params);
  }

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) async {
    otpCalls.add(params);
    return const Right('Code sent');
  }

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) async {
    otpCalls.add(params);
    return const Right('4321');
  }
}

class SilentAlertService implements BaseAlertService {
  final List<String> messages = [];
  @override
  void showAlert(String message, {String? title}) => messages.add(message);
  @override
  void showErrorMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
  @override
  void showSuccessMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
}

/// Registers what auth screens resolve from GetIt.
Future<RecordingAuthRepository> setUpAuthScreens() async {
  await getIt.reset();
  EnvironmentConfig.initialize(
    environment: AppEnvironment.development,
    values: const FakeEnvValues(),
  );
  HydratedBloc.storage = InMemoryHydratedStorage();
  final repo = RecordingAuthRepository();
  final useCase = AuthUseCase(repo);
  getIt
    ..registerSingleton<BaseAlertService>(SilentAlertService())
    ..registerSingleton<AuthUseCase>(useCase)
    ..registerFactory(() => LoginBloc(authUseCase: useCase))
    ..registerFactory(() => SignUpBloc(authUseCase: useCase))
    ..registerFactory(() => VerifyOtpBloc(authUseCase: useCase))
    ..registerFactory(() => ForgotPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => ResetPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => SocialSignInCubit(authUseCase: useCase))
    ..registerFactory(() => SocialPhoneCubit(authUseCase: useCase))
    ..registerFactory(() => LogoutCubit(authUseCase: useCase))
    ..registerFactory(
      () => ProfileCubit(
        profileUseCase: ProfileUseCase(FakeProfileRepository(repo)),
        authUseCase: useCase,
      ),
    )
    ..registerFactory(
      () => ChangeContactCubit(
        profileUseCase: ProfileUseCase(FakeProfileRepository(repo)),
        authUseCase: AuthUseCase(OtpAuthRepository()),
      ),
    )
    ..registerFactory(() => ChangePasswordCubit(authUseCase: useCase))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: useCase))
    ..registerFactory(
      () => UnreadChatsCubit(
        chatUseCase: ChatUseCase(FakeChatRepository()..unreadCount = 2),
      ),
    )
    ..registerLazySingleton(() => CardUseCase(FakeCardRepository()))
    ..registerFactory(
      () => AddCardCubit(cardUseCase: CardUseCase(FakeCardRepository())),
    )
    ..registerFactory(
      () => HomeCubit(
        authUseCase: useCase,
        locationService: getIt(),
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        mapsService: getIt(),
      ),
    )
    ..registerFactory(
      () => TripHistoryCubit(
        rideTracking: fakeRideTracking(),
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(),
      ),
    )
    ..registerLazySingleton<BaseLocationService>(FakeLocationService.new)
    ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
    ..registerFactoryParam<TripRouteCubit, String, void>(
      (id, _) => TripRouteCubit(tripId: id, mapsService: getIt()),
    )
    ..registerFactoryParam<TripDetailsCubit, String, void>(
      (id, _) => TripDetailsCubit(
        tripId: id,
        bookingUpdates: fakeBookingUpdates(),
        rideTracking: fakeRideTracking(),
      ),
    )
    ..registerFactory(
      () => DriverLocationCubit(rideTracking: fakeRideTracking()),
    )
    ..registerFactory(
      () => PeerUnreadCubit(
        chatUseCase: ChatUseCase(
          FakeChatRepository()
            ..peerUnread = const PeerUnreadCount(
              conversationId: 'me.d1',
              unreadMessages: 2,
            ),
        ),
      ),
    )
    ..registerFactory(
      () => BookingRequestCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(
      () => ChooseLocationCubit(
        mapsService: getIt(),
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
      ),
    )
    ..registerFactory(
      () => ChooseOnMapCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(
      () => HourlySettingsCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
      ),
    )
    ..registerFactory(
      () => ChooseVehicleCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
      ),
    )
    ..registerFactory(
      () => RideSummaryCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(),
        cardUseCase: CardUseCase(
          FakeCardRepository(const [
            PaymentMethodEntity(
              id: 'fake-card',
              maskedCard: 'xxxx-xxxx-xxxx-4242',
              isDefault: true,
            ),
          ]),
        ),
        authUseCase: useCase,
      ),
    )
    ..registerFactoryParam<RideTripCubit, RideSummaryArgs, void>(
      (args, _) => RideTripCubit(
        draft: args.draft,
        vehicle: args.vehicle,
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
      ),
    )
    ..registerFactory(() => RideEstimateCubit(mapsService: getIt()))
    ..registerFactory(
      () => PickupDateTimeCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
      ),
    )
    ..registerFactory(
      () => CancelTripCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(),
      ),
    );
  return repo;
}

Widget authApp(Widget home) => MaterialApp(
  theme: AppLightTheme.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
