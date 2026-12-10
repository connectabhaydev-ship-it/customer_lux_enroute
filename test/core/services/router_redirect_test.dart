import 'package:customer_lux_enroute/core/services/navigation_service/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('splash forwards by session', () {
    expect(authRedirect(location: '/splash', signedIn: true), '/home');
    expect(authRedirect(location: '/splash', signedIn: false), '/welcome');
  });

  test('signed out can only use auth routes; signed in never sees them', () {
    expect(authRedirect(location: '/home', signedIn: false), '/welcome');
    expect(authRedirect(location: '/login', signedIn: false), isNull);
    expect(authRedirect(location: '/verify-otp', signedIn: false), isNull);
    expect(authRedirect(location: '/login', signedIn: true), '/home');
    expect(authRedirect(location: '/home', signedIn: true), isNull);
  });

  test('shared screens open signed in or out', () {
    for (final path in ['/web-page', '/image-viewer']) {
      expect(authRedirect(location: path, signedIn: false), isNull);
      expect(authRedirect(location: path, signedIn: true), isNull);
    }
  });
}
