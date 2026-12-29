import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/features/routes/planning.dart';

RouteRow route({required String date, String? startTime}) {
  final t = DateTime.utc(2026);
  return RouteRow(
    id: 'r', version: 1, createdAt: t, updatedAt: t, name: 'R', routeDate: date, status: 'active', notes: '', startMode: 'gps', endMode: 'open',
    startTime: startTime, breaks: '[]', zones: '[]', orderMode: 'optimized', defaultDwellSeconds: 120, planEstimated: false);
}

void main() {
  final now = DateTime(2026, 12, 29, 14, 30);
  int start(RouteRow r, {bool driving = false}) => Planner.startSecondsOf(r, driving: driving, now: now);
  const h = 3600;

  test('a plan starts at the planned time, else now for today, else 08:00', () {
    expect(start(route(date: '2026-12-29', startTime: '09:15')), 9.25 * h);
    expect(start(route(date: '2026-12-29')), 14.5 * h);
    expect(start(route(date: '2026-12-30')), 8 * h);
  });

  test('while driving, the rest of the route starts now', () {
    expect(start(route(date: '2026-12-29', startTime: '08:00'), driving: true), 14.5 * h);
    expect(start(route(date: '2026-12-28', startTime: '08:00'), driving: true), 14.5 * h);
  });

  test('a route for a later day keeps its planned time', () {
    expect(start(route(date: '2026-12-30', startTime: '09:15'), driving: true), 9.25 * h);
  });
}
