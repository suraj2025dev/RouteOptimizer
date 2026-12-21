import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/drive/nav_logic.dart';

void main() {
  // A straight street going north 1 km, a right turn, then 500 m east.
  final d = Directions(
    shape: [(-33.9000, 151.2000), (-33.8955, 151.2000), (-33.8910, 151.2000), (-33.8910, 151.2054)],
    distanceMeters: 1500,
    durationSeconds: 150,
    maneuvers: const [
      Maneuver(type: 1, instruction: 'Drive north', lengthMeters: 1000, beginIndex: 0, endIndex: 2),
      Maneuver(type: 10, instruction: 'Turn right', verbalPre: 'Turn right onto Pitt Street.', lengthMeters: 500, beginIndex: 2, endIndex: 3),
      Maneuver(type: 4, instruction: 'You have arrived', lengthMeters: 0, beginIndex: 3, endIndex: 3),
    ],
  );

  test('on the line, before the turn', () {
    final s = NavMath.locate(d, -33.8930, 151.20005);
    expect(s.offRouteMeters, lessThan(10));
    expect(s.next!.instruction, 'Turn right');
    expect(s.toNextMeters, closeTo(222, 15));
    expect(s.arrived, isFalse);
  });

  test('after the turn the next maneuver is arrival', () {
    final s = NavMath.locate(d, -33.8910, 151.2020, fromSegment: 2);
    expect(s.next!.isArrival, isTrue);
    expect(s.remainingMeters, closeTo(312, 20));
  });

  test('off the line is measured', () {
    final s = NavMath.locate(d, -33.8930, 151.2020);
    expect(s.offRouteMeters, greaterThan(150));
  });

  test('arrives near the end', () {
    expect(NavMath.locate(d, -33.8910, 151.20535).arrived, isTrue);
  });

  test('announcements fire once per threshold', () {
    expect(NavMath.announceThreshold(380, 10, {}), 400);
    expect(NavMath.announceThreshold(380, 10, {400}), isNull);
    expect(NavMath.announceThreshold(55, 10, {400}), 60);
    expect(NavMath.announceThreshold(900, 25, {}), 1000);
  });

  test('distance text', () {
    expect(NavMath.distanceText(1234), '1.2 km');
    expect(NavMath.distanceText(234), '250 m');
    expect(NavMath.distanceText(44), '40 m');
  });
}
