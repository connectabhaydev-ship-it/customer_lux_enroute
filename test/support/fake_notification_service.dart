import 'package:customer_lux_enroute/core/services/services.dart';

/// No Firebase in tests: records permission requests, returns a fixed token.
class FakeNotificationService implements BaseNotificationService {
  FakeNotificationService({this.token = 'fcm-token'});

  final String? token;
  int permissionRequests = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async => permissionRequests++;

  @override
  Future<String?> deviceToken() async => token;
}
