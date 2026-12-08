import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'route_service.dart';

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

    // Distance along the real route (includes the change of line at Old High Court).
    double distance = RouteService.distanceKm(fromStation, toStation);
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
    name: "Guest User",
    email: "guest@gujaratmetro.in",
    mobile: "",
  );
  bool isLoggedIn = false;
  List<TicketModel> userTickets = [];

  // Preferences & Settings
  String selectedLanguage = "English"; // English, Gujarati, Hindi, Urdu, Spanish, Arabic, Italian, French
  ThemeMode themeMode = ThemeMode.system; // System, Light, Dark
  bool promoMessagesEnabled = true;
  bool locationEnabled = false;

  void setUser(String email, {String? name}) {
    userProfile.email = email;
    if (name != null && name.isNotEmpty) {
      userProfile.name = name;
    } else {
      userProfile.name = email.split('@')[0];
    }
    isLoggedIn = true;
    _saveSession();
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Remembered login: the signed-in user is kept on the device until Logout.
  // --------------------------------------------------------------------------
  static const _kEmail = 'session_email';
  static const _kName = 'session_name';
  static const _kMobile = 'session_mobile';
  static const _kEmergency = 'session_emergency';

  /// Restores a saved login (called from the splash screen at app start).
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_kEmail);
      if (email == null || email.isEmpty) return;
      userProfile = UserProfile(
        name: prefs.getString(_kName) ?? email.split('@')[0],
        email: email,
        mobile: prefs.getString(_kMobile) ?? '',
        emergencyContact: prefs.getString(_kEmergency) ?? '+91 112',
      );
      isLoggedIn = true;
      notifyListeners();
    } catch (_) {
      // Storage unavailable: fall back to asking the user to sign in.
    }
  }

  Future<void> _saveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kEmail, userProfile.email);
      await prefs.setString(_kName, userProfile.name);
      await prefs.setString(_kMobile, userProfile.mobile);
      await prefs.setString(_kEmergency, userProfile.emergencyContact);
    } catch (_) {}
  }

  Future<void> _clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in [_kEmail, _kName, _kMobile, _kEmergency]) {
        await prefs.remove(k);
      }
    } catch (_) {}
  }

  void setGuestUser() {
    userProfile = UserProfile(
      name: "Guest User",
      email: "guest@gujaratmetro.in",
      mobile: "",
    );
    isLoggedIn = false;
    _clearSession();
    notifyListeners();
  }

  void updateProfileDetails({required String name, required String email, required String mobile, required String emergency}) {
    userProfile.name = name;
    userProfile.email = email;
    userProfile.mobile = mobile;
    userProfile.emergencyContact = emergency;
    if (isLoggedIn) _saveSession();
    notifyListeners();
  }

  void setLanguage(String lang) {
    selectedLanguage = lang;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setPromoMessages(bool val) {
    promoMessagesEnabled = val;
    notifyListeners();
  }

  void setLocationEnabled(bool val) {
    locationEnabled = val;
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
    _clearSession();
    notifyListeners();
  }

  void addTicket(TicketModel ticket) {
    userTickets.insert(0, ticket);
    notifyListeners();
  }
}

final globalAppState = AppState();
