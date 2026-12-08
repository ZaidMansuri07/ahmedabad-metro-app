import 'package:flutter_test/flutter_test.dart';
import 'package:metro_ahmedabed/app_state.dart';
import 'package:metro_ahmedabed/models.dart';
import 'package:metro_ahmedabed/route_service.dart';
import 'package:metro_ahmedabed/train_status_service.dart';
import 'package:metro_ahmedabed/trip_insights.dart';

void main() {
  group('RouteService', () {
    test('same line is a direct ride', () {
      final p = RouteService.plan('Vastral Gam', 'Thaltej Gam');
      expect(p.legs.length, 1);
      expect(p.totalStops, 16);
      expect(p.distanceKm, closeTo(21.1, 0.01));
      expect(p.legs.first.towards, 'Thaltej Gam');
    });

    test('cross line changes at Old High Court', () {
      final p = RouteService.plan('Vastral Gam', 'APMC');
      expect(p.needsInterchange, isTrue);
      expect(p.legs[0].to.name, 'Old High Court');
      expect(p.legs[1].towards, 'APMC');
      expect(p.totalStops, 9 + 6);
      expect(p.distanceKm, closeTo(12.5 + 8.5, 0.01));
      expect(p.estimatedMinutes, (15 * minutesPerStop).round() + interchangeMinutes);
    });

    test('NS station to EW station also works', () {
      final p = RouteService.plan('Motera Stadium', 'Thaltej');
      expect(p.legs.map((l) => l.line).toList(), ['NS', 'EW']);
    });

    test('cross-line fare uses real distance (was 0 km before)', () {
      // 21 km -> highest slab below 25 km.
      expect(FareService.calculateFare('Vastral Gam', 'APMC'), 25.0);
    });
  });

  group('TrainStatusService', () {
    const table = [
      {'line': 'East-West Line (EW)', 'dayType': 'Weekdays (Mon-Fri)', 'firstTrain': '06:20 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 10 Mins', 'offPeakFrequency': 'Every 15 Mins'},
    ];
    // 2026-12-08 is a Tuesday.
    test('countdown off-peak', () {
      final s = TrainStatusService.statusFor(table, 'EW', DateTime(2026, 12, 8, 14, 0));
      // Trains at 06:20 + 15n -> 14:05 is next.
      expect(s.minutesToNextTrain, 5);
      expect(s.lastTrainSoon, isFalse);
    });

    test('last train warning within an hour', () {
      final s = TrainStatusService.statusFor(table, 'EW', DateTime(2026, 12, 8, 21, 30));
      expect(s.lastTrainSoon, isTrue);
      expect(s.minutesToLastTrain, 30);
    });

    test('closed after last train and before first', () {
      expect(TrainStatusService.statusFor(table, 'EW', DateTime(2026, 12, 8, 23, 0)).running, isFalse);
      expect(TrainStatusService.statusFor(table, 'EW', DateTime(2026, 12, 8, 5, 0)).minutesToNextTrain, 80);
    });

    test('peak hour is crowded', () {
      expect(TrainStatusService.crowdLevel(DateTime(2026, 12, 8, 9, 0)), CrowdLevel.high);
      expect(TrainStatusService.crowdLevel(DateTime(2026, 12, 13, 9, 0)), CrowdLevel.low); // Sunday
    });
  });

  test('TripInsights totals', () {
    final ins = TripInsights.from([
      TicketModel(ticketId: 'A', userEmail: 'a@b.c', fromStation: 'Vastral Gam', toStation: 'Thaltej Gam', passengers: 2, amount: 50, journeyType: 'Single', timestamp: ''),
      TicketModel(ticketId: 'B', userEmail: 'a@b.c', fromStation: 'Vastral Gam', toStation: 'Thaltej Gam', passengers: 1, amount: 25, journeyType: 'Single', timestamp: ''),
    ]);
    expect(ins.trips, 2);
    expect(ins.passengerTrips, 3);
    expect(ins.spent, 75);
    expect(ins.distanceKm, closeTo(63.3, 0.01));
    expect(ins.co2SavedKg, closeTo(63.3 * 0.14, 0.01));
    expect(ins.favouriteRouteCount, 2);
  });
}
