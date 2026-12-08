import 'app_state.dart';
import 'models.dart';

// ============================================================================
// ROUTE SERVICE
// Works out the real path between two stations on the EW / NS network,
// including the change of line at Old High Court, the distance travelled,
// the number of stops and an estimated travel time.
// ============================================================================

const String interchangeStationName = "Old High Court";

/// Average time between two neighbouring stations (running + dwell), in minutes.
const double minutesPerStop = 2.2;

/// Extra time to walk between platforms and wait for the connecting train.
const int interchangeMinutes = 6;

class RouteLeg {
  final String line; // "EW" or "NS"
  final Station from;
  final Station to;

  const RouteLeg({required this.line, required this.from, required this.to});

  int get stops => (to.sequence - from.sequence).abs();
  double get distanceKm => (to.distanceKm - from.distanceKm).abs();
  String get lineName => line == "EW" ? "East-West Line" : "North-South Line";

  /// Name of the terminal station the train is heading towards.
  String get towards {
    final stations = line == "EW" ? ewLineStations : nsLineStations;
    return to.sequence > from.sequence ? stations.last.name : stations.first.name;
  }
}

class RoutePlan {
  final List<RouteLeg> legs;

  const RoutePlan(this.legs);

  bool get needsInterchange => legs.length > 1;
  int get totalStops => legs.fold(0, (sum, l) => sum + l.stops);
  double get distanceKm => legs.fold(0.0, (sum, l) => sum + l.distanceKm);

  int get estimatedMinutes {
    if (legs.isEmpty) return 0;
    final ride = (totalStops * minutesPerStop).round();
    return ride + (needsInterchange ? interchangeMinutes : 0);
  }
}

class RouteService {
  static List<Station> _line(String line) => line == "EW" ? ewLineStations : nsLineStations;

  static Station? _find(String name, String line) {
    for (final s in _line(line)) {
      if (s.name == name) return s;
    }
    return null;
  }

  /// Plans a route. Returns an empty plan when the stations are the same or unknown.
  static RoutePlan plan(String fromName, String toName) {
    if (fromName == toName) return const RoutePlan([]);

    // 1. Both stations on the same line: ride straight there.
    for (final line in ["EW", "NS"]) {
      final a = _find(fromName, line);
      final b = _find(toName, line);
      if (a != null && b != null) {
        return RoutePlan([RouteLeg(line: line, from: a, to: b)]);
      }
    }

    // 2. Different lines: change at Old High Court.
    for (final fromLine in ["EW", "NS"]) {
      final toLine = fromLine == "EW" ? "NS" : "EW";
      final a = _find(fromName, fromLine);
      final b = _find(toName, toLine);
      if (a != null && b != null) {
        final changeA = _find(interchangeStationName, fromLine)!;
        final changeB = _find(interchangeStationName, toLine)!;
        return RoutePlan([
          RouteLeg(line: fromLine, from: a, to: changeA),
          RouteLeg(line: toLine, from: changeB, to: b),
        ]);
      }
    }
    return const RoutePlan([]);
  }

  /// Real distance in km between two stations along the network.
  static double distanceKm(String fromName, String toName) => plan(fromName, toName).distanceKm;
}
