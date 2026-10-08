import 'package:flutter/foundation.dart';
import 'models.dart';

// ============================================================================
// STATIONS DATABASE (EAST-WEST & NORTH-SOUTH CORRIDORS)
// ============================================================================

final List<Station> ewLineStations = const [
  Station(id: "EW1", name: "Vastral Gam", line: "EW", sequence: 1, distanceKm: 0.0),
  Station(id: "EW2", name: "Nirant Cross Road", line: "EW", sequence: 2, distanceKm: 1.2),
  Station(id: "EW3", name: "Vastral", line: "EW", sequence: 3, distanceKm: 2.4),
  Station(id: "EW4", name: "Rabari Colony", line: "EW", sequence: 4, distanceKm: 3.8),
  Station(id: "EW5", name: "Amraivadi", line: "EW", sequence: 5, distanceKm: 5.0),
  Station(id: "EW6", name: "Apparel Park", line: "EW", sequence: 6, distanceKm: 6.3),
  Station(id: "EW7", name: "Kankariya East", line: "EW", sequence: 7, distanceKm: 8.1),
  Station(id: "EW8", name: "Kalupur Metro Station", line: "EW", sequence: 8, distanceKm: 9.6),
  Station(id: "EW9", name: "Gheekanta", line: "EW", sequence: 9, distanceKm: 11.0),
  Station(id: "EW10", name: "Old High Court", line: "EW", sequence: 10, distanceKm: 12.5, isInterchange: true),
  Station(id: "EW11", name: "Stadium", line: "EW", sequence: 11, distanceKm: 13.9),
  Station(id: "EW12", name: "Commerce Six Road", line: "EW", sequence: 12, distanceKm: 15.2),
  Station(id: "EW13", name: "Gujarat University", line: "EW", sequence: 13, distanceKm: 16.5),
  Station(id: "EW14", name: "Gurukul Road", line: "EW", sequence: 14, distanceKm: 17.8),
  Station(id: "EW15", name: "Doordarshan Kendra", line: "EW", sequence: 15, distanceKm: 19.1),
  Station(id: "EW16", name: "Thaltej", line: "EW", sequence: 16, distanceKm: 20.3),
  Station(id: "EW17", name: "Thaltej Gam", line: "EW", sequence: 17, distanceKm: 21.1),
];

final List<Station> nsLineStations = const [
  Station(id: "NS1", name: "APMC", line: "NS", sequence: 1, distanceKm: 0.0),
  Station(id: "NS2", name: "Jivraj Park", line: "NS", sequence: 2, distanceKm: 1.4),
  Station(id: "NS3", name: "Rajiv Nagar Metro Station", line: "NS", sequence: 3, distanceKm: 2.8),
  Station(id: "NS4", name: "Shreyas", line: "NS", sequence: 4, distanceKm: 4.1),
  Station(id: "NS5", name: "Paldi", line: "NS", sequence: 5, distanceKm: 5.5),
  Station(id: "NS6", name: "Gandhigram Metro Station", line: "NS", sequence: 6, distanceKm: 7.0),
  Station(id: "NS7", name: "Old High Court", line: "NS", sequence: 7, distanceKm: 8.5, isInterchange: true),
  Station(id: "NS8", name: "Usmanpura Metro Station", line: "NS", sequence: 8, distanceKm: 9.8),
  Station(id: "NS9", name: "Vijay Nagar Metro Station", line: "NS", sequence: 9, distanceKm: 11.2),
  Station(id: "NS10", name: "Vadaj", line: "NS", sequence: 10, distanceKm: 12.6),
  Station(id: "NS11", name: "Ranip", line: "NS", sequence: 11, distanceKm: 14.0),
  Station(id: "NS12", name: "Sabarmati Metro Station", line: "NS", sequence: 12, distanceKm: 15.5),
  Station(id: "NS13", name: "AEC", line: "NS", sequence: 13, distanceKm: 16.9),
  Station(id: "NS14", name: "Sabarmati Railway Station", line: "NS", sequence: 14, distanceKm: 18.2),
  Station(id: "NS15", name: "Motera Stadium", line: "NS", sequence: 15, distanceKm: 19.8),
];

List<Station> get allStations {
  final list = <Station>[...ewLineStations];
  for (var s in nsLineStations) {
    if (!list.any((existing) => existing.name == s.name)) {
      list.add(s);
    }
  }
  return list;
}

// ============================================================================
// FARE SERVICE
// ============================================================================

class FareService {
  static double calculateFare(String fromStation, String toStation, {String journeyType = "Single"}) {
    if (fromStation == toStation || fromStation.isEmpty || toStation.isEmpty) {
      return 0.0;
    }

    final all = allStations;
    Station s1 = all.firstWhere((element) => element.name == fromStation, orElse: () => ewLineStations.first);
    Station s2 = all.firstWhere((element) => element.name == toStation, orElse: () => ewLineStations.last);

    double distance = (s1.distanceKm - s2.distanceKm).abs();
    if (distance == 0) distance = 4.5;

    double baseFare = 5.0;
    if (distance <= 2.5) {
      baseFare = 5.0;
    } else if (distance <= 5.0) {
      baseFare = 10.0;
    } else if (distance <= 12.0) {
      baseFare = 15.0;
    } else if (distance <= 18.0) {
      baseFare = 20.0;
    } else if (distance <= 25.0) {
      baseFare = 25.0;
    } else {
      baseFare = 30.0;
    }

    if (journeyType == "Return") {
      return baseFare * 1.8;
    }
    return baseFare;
  }
}

// ============================================================================
// GLOBAL APP STATE
// ============================================================================

class AppState extends ChangeNotifier {
  UserProfile userProfile = UserProfile(
    name: "Gujarat Commuter",
    email: "guest@gujaratmetro.in",
    mobile: "+91 9876543210",
  );
  bool isLoggedIn = false;
  List<TicketModel> userTickets = [];

  void setUser(String email, {String? name}) {
    userProfile.email = email;
    if (name != null && name.isNotEmpty) {
      userProfile.name = name;
    } else {
      userProfile.name = email.split('@')[0];
    }
    isLoggedIn = true;
    notifyListeners();
  }

  void updateProfileDetails({required String name, required String email, required String mobile, required String emergency}) {
    userProfile.name = name;
    userProfile.email = email;
    userProfile.mobile = mobile;
    userProfile.emergencyContact = emergency;
    notifyListeners();
  }

  void logout() {
    userProfile = UserProfile(
      name: "Guest User",
      email: "",
      mobile: "",
    );
    isLoggedIn = false;
    userTickets.clear();
    notifyListeners();
  }

  void addTicket(TicketModel ticket) {
    userTickets.insert(0, ticket);
    notifyListeners();
  }
}

final globalAppState = AppState();
