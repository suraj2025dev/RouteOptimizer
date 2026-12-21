import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/core/theme/solar.dart';

void main() {
  // Reference times from NOAA's solar calculator, to within 3 minutes.
  void near(DateTime? actual, DateTime expected) {
    expect(actual, isNotNull);
    expect(actual!.difference(expected).inMinutes.abs(), lessThanOrEqualTo(3), reason: '$actual vs $expected');
  }

  test('Kathmandu, 21 June 2026 (UTC+5:45)', () {
    final t = SolarTimes.forDay(DateTime.utc(2026, 6, 21), 27.7103, 85.3222);
    near(t.sunrise, DateTime.utc(2026, 6, 20, 23, 22)); // 05:07 NPT
    near(t.sunset, DateTime.utc(2026, 6, 21, 13, 21)); // 19:06 NPT
  });

  test('Sydney, 21 December 2026 (UTC+11)', () {
    final t = SolarTimes.forDay(DateTime.utc(2026, 12, 21), -33.8688, 151.2093);
    near(t.sunrise, DateTime.utc(2026, 12, 20, 18, 41)); // 05:41 AEDT
    near(t.sunset, DateTime.utc(2026, 12, 21, 9, 5)); // 20:05 AEDT
  });

  test('isDay across UTC midnight', () {
    // 10:00 AEDT on 21 Dec is 23:00 UTC on 20 Dec: daytime in Sydney.
    expect(SolarTimes.isDay(DateTime.utc(2026, 12, 20, 23), -33.8688, 151.2093), isTrue);
    // 23:00 AEDT is 12:00 UTC: night.
    expect(SolarTimes.isDay(DateTime.utc(2026, 12, 21, 12), -33.8688, 151.2093), isFalse);
    // Kathmandu noon NPT (06:15 UTC): day; midnight NPT (18:15 UTC): night.
    expect(SolarTimes.isDay(DateTime.utc(2026, 3, 1, 6, 15), 27.71, 85.32), isTrue);
    expect(SolarTimes.isDay(DateTime.utc(2026, 3, 1, 18, 15), 27.71, 85.32), isFalse);
  });

  test('polar day and night', () {
    expect(SolarTimes.isDay(DateTime.utc(2026, 6, 21, 0), 78.2, 15.6), isTrue); // Svalbard midsummer midnight
    expect(SolarTimes.isDay(DateTime.utc(2026, 12, 21, 12), 78.2, 15.6), isFalse); // Svalbard midwinter noon
  });
}
