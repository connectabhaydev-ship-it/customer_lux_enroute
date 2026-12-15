import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/route_progress.dart';
import 'package:flutter_test/flutter_test.dart';

/// [n] points north from 30,76, about 111 m apart.
List<GeoPoint> northRoute(int n) => [
  for (var i = 0; i < n; i++) GeoPoint(30 + i * 0.001, 76),
];

void main() {
  final points = northRoute(21);
  RouteProgress start() => RouteProgress.start(points, to: points.last);

  test('starts with the whole route ahead', () {
    expect(start().remaining, points);
  });

  test('cuts off the travelled part; the car point leads the rest', () {
    final p = start().advance(const GeoPoint(30.0035, 76));
    expect(p.segment, 3);
    expect(p.remaining.first.latitude, closeTo(30.0035, 1e-9));
    expect(p.remaining.length, points.length - 3);
    expect(p.remaining.last, points.last);
  });

  test('GPS noise beside the road still matches', () {
    final p = start().advance(const GeoPoint(30.002, 76.0003));
    expect(p.segment, 2);
  });

  test('never goes back: a fix behind leaves the route ahead as it is', () {
    final at5 = start().advance(const GeoPoint(30.005, 76));
    final back = at5.advance(const GeoPoint(30.0049, 76));
    expect(back.segment, at5.segment);
    expect(back.fraction, at5.fraction);
    expect(back.remaining.length, at5.remaining.length);
  });

  test('off the route nothing changes; back on it further ahead, the '
      'travelled part is cut off again', () {
    final at10 = start().advance(const GeoPoint(30.01, 76));
    expect(identical(at10.advance(const GeoPoint(30.002, 76)), at10), isTrue);
    expect(identical(at10.advance(const GeoPoint(30.012, 77)), at10), isTrue);
    expect(at10.advance(const GeoPoint(30.013, 76)).segment, 13);
  });

  test('a loop passing near the start does not cut the future route', () {
    // North 5 points, east, then back south 30 m east of the way up.
    final loop = [
      ...northRoute(6),
      const GeoPoint(30.005, 76.0003),
      for (var i = 4; i >= 0; i--) GeoPoint(30 + i * 0.001, 76.0003),
    ];
    final p = RouteProgress.start(
      loop,
      to: loop.last,
    ).advance(const GeoPoint(30.0002, 76.0002));
    expect(p.segment, 0);
    expect(p.remaining.length, loop.length);
  });

  test('a fix far ahead (after a gap) still matches further on', () {
    final p = start().advance(const GeoPoint(30.015, 76));
    expect(p.segment, 15);
  });

  test('an unchanged fix returns the same progress (no new state)', () {
    final p = start().advance(const GeoPoint(30.003, 76));
    expect(identical(p.advance(const GeoPoint(30.003, 76)), p), isTrue);
  });

  group('reaching the end', () {
    // About 77 m east of the line's end: off the road it ends on.
    const pin = GeoPoint(30.02, 76.0008);
    RouteProgress toPin() =>
        RouteProgress.start(points, to: pin, driverId: 'd1');

    test('by another road: the whole line goes and stays gone', () {
      final at5 = toPin().advance(const GeoPoint(30.005, 76), clearAtEnd: true);
      final p = at5.advance(pin, clearAtEnd: true);
      expect(p.reached, isTrue);
      expect(p.remaining, isEmpty);
      expect(p.fetchedFor(pin, driverId: 'd2'), isFalse);
      for (final fix in const [
        GeoPoint(30.0195, 76),
        GeoPoint(30.02, 76.003),
        GeoPoint(30.01, 76),
      ]) {
        expect(identical(p.advance(fix, clearAtEnd: true), p), isTrue);
      }
    });

    test('along the line: the rest goes', () {
      final p = start().advance(const GeoPoint(30.0195, 76), clearAtEnd: true);
      expect(p.remaining, isEmpty);
    });

    test('standing still on the line when it counts as reached', () {
      const fix = GeoPoint(30.0195, 76);
      final p = start().advance(fix);
      expect(p.remaining, isNotEmpty);
      expect(p.advance(fix, clearAtEnd: true).remaining, isEmpty);
    });

    test('off the line and over 100 m away: unchanged', () {
      final p = toPin();
      final fix = GeoPoint(pin.latitude, pin.longitude + 0.0012);
      expect(identical(p.advance(fix, clearAtEnd: true), p), isTrue);
    });

    test('passing it with a U-turn still ahead keeps the rest', () {
      // Past the pickup at 30.01 up to 30.013, then back on the other side.
      final uTurn = [
        ...northRoute(14),
        for (var i = 13; i >= 10; i--) GeoPoint(30 + i * 0.001, 76.0002),
      ];
      final passing = RouteProgress.start(
        uTurn,
        to: uTurn.last,
      ).advance(const GeoPoint(30.0099, 76), clearAtEnd: true);
      expect(passing.reached, isFalse);
      expect(passing.remaining.first.latitude, closeTo(30.0099, 1e-9));
      expect(passing.remaining.last, uTurn.last);
    });

    test('without clearAtEnd nothing is cleared', () {
      final p = toPin();
      expect(identical(p.advance(pin), p), isTrue);
      expect(start().advance(points.last).reached, isFalse);
    });
  });

  test('json keeps the route and its end, not the progress', () {
    final p = start().advance(const GeoPoint(30.003, 76));
    final back = RouteProgress.fromJson(p.toJson())!;
    expect(back.points, points);
    expect(back.to, points.last);
    expect(back.segment, 0);
    expect(RouteProgress.fromJson({'points': 'x'}), isNull);
  });

  test('the fixed start survives progress and json', () {
    final p = RouteProgress.start(points, to: points.last, from: points.first);
    expect(p.advance(const GeoPoint(30.003, 76)).from, points.first);
    expect(p.advance(const GeoPoint(30.003, 77)).from, points.first);
    expect(RouteProgress.fromJson(p.toJson())!.from, points.first);
  });

  test('fetched for: same end, and same start when both know one', () {
    final (from, to) = (points.first, points.last);
    const other = GeoPoint(31, 76);
    final p = RouteProgress.start(points, to: to, from: from);
    expect(p.fetchedFor(to, from: from), isTrue);
    expect(p.fetchedFor(to), isTrue);
    expect(p.fetchedFor(to, from: other), isFalse);
    expect(p.fetchedFor(other, from: from), isFalse);
    expect(start().fetchedFor(to, from: other), isTrue);
  });

  test(
    'the driver survives progress and json; another one needs a new route',
    () {
      final p = RouteProgress.start(points, to: points.last, driverId: 'd1');
      final back = RouteProgress.fromJson(
        p.advance(const GeoPoint(30.003, 76)).toJson(),
      )!;
      expect(back.driverId, 'd1');
      expect(back.fetchedFor(points.last, driverId: 'd1'), isTrue);
      expect(back.fetchedFor(points.last, driverId: 'd2'), isFalse);
      expect(start().fetchedFor(points.last, driverId: 'd2'), isTrue);
    },
  );

  test('an old cache without a start still loads', () {
    final old = start().toJson()..remove('from');
    final back = RouteProgress.fromJson(old)!;
    expect(back.points, points);
    expect(back.from, isNull);
  });
}
