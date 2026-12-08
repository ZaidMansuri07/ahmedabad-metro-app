import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'models.dart';

String globalAppsScriptUrl =
    "https://script.google.com/macros/s/AKfycbzh79GM7lTfEvWtlbnRbUpmSGVQqceK1sNIpyBaqDL28gcUSBC2ARhnO65eDMRNsW6j/exec";

class ApiService {
  /// Asks the Apps Script backend to email a 4-digit OTP.
  /// The OTP itself never comes back to the app: the user must read it from their inbox.
  static Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=send_otp&email=${Uri.encodeComponent(email.trim())}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == 'success',
          'message': data['message'] ??
              (data['status'] == 'success' ? 'OTP sent to $email' : 'Failed to send OTP email'),
        };
      }
      return {'success': false, 'message': 'Server error (${response.statusCode}). Try again.'};
    } catch (e) {
      debugPrint("API sendOtp error: $e");
      return {'success': false, 'message': 'No internet connection or server unreachable.'};
    }
  }

  /// Verifies the OTP on the server. Returns null on success, or an error message.
  static Future<String?> verifyOtp(String email, String otp, {String? name}) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=verify_otp&email=${Uri.encodeComponent(email.trim())}&otp=${Uri.encodeComponent(otp.trim())}&name=${Uri.encodeComponent(name ?? '')}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['valid'] == true) return null;
        return data['message']?.toString() ?? 'Invalid OTP code.';
      }
      return 'Server error (${response.statusCode}). Try again.';
    } catch (e) {
      debugPrint("API verifyOtp error: $e");
      return 'No internet connection or server unreachable.';
    }
  }

  /// Fetches Station List dynamically from Google Sheets 'Stations' Sheet
  static Future<List<Station>> fetchStationsFromSheet() async {
    try {
      final uri = Uri.parse("$globalAppsScriptUrl?action=get_stations");
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['stations'] != null && data['stations'] is List) {
          final list = (data['stations'] as List).map((s) {
            return Station(
              id: s['id'] ?? '',
              name: s['name'] ?? '',
              line: s['line'] ?? 'EW',
              sequence: int.tryParse(s['sequence']?.toString() ?? '1') ?? 1,
              distanceKm: double.tryParse(s['distanceKm']?.toString() ?? '0.0') ?? 0.0,
              isInterchange: s['isInterchange'] == true,
            );
          }).toList();
          if (list.isNotEmpty) return list;
        }
      }
    } catch (e) {
      debugPrint("Fetch Stations API error: $e");
    }
    return [];
  }

  /// Fetches ticket price dynamically from Google Sheets
  static Future<double?> fetchFareFromSheet(String fromStation, String toStation, String journeyType) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=get_fares&fromStation=${Uri.encodeComponent(fromStation)}&toStation=${Uri.encodeComponent(toStation)}&journeyType=${Uri.encodeComponent(journeyType)}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['fare'] != null) {
          return double.tryParse(data['fare'].toString());
        }
      }
    } catch (e) {
      debugPrint("Fetch Fare API error: $e");
    }
    return null;
  }

  /// Fetches Timetable schedule dynamically from Google Sheets
  static Future<List<Map<String, String>>> fetchTimetableFromSheet() async {
    try {
      final uri = Uri.parse("$globalAppsScriptUrl?action=get_timetable");
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['timetable'] != null && data['timetable'] is List) {
          return (data['timetable'] as List).map<Map<String, String>>((item) {
            return {
              'line': item['line']?.toString() ?? '',
              'dayType': item['dayType']?.toString() ?? '',
              'firstTrain': item['firstTrain']?.toString() ?? '',
              'lastTrain': item['lastTrain']?.toString() ?? '',
              'peakFrequency': item['peakFrequency']?.toString() ?? '',
              'offPeakFrequency': item['offPeakFrequency']?.toString() ?? '',
            };
          }).toList();
        }
      }
    } catch (e) {
      debugPrint("Fetch Timetable API error: $e");
    }
    return [];
  }

  /// Books ticket and inserts a new row directly into Google Sheets "Bookings" sheet
  static Future<TicketModel?> bookTicket({
    required String email,
    required String fromStation,
    required String toStation,
    required int passengers,
    required double fare,
    required String journeyType,
  }) async {
    final ticketId = "GMRC${Random().nextInt(89999) + 10000}";
    final timestamp = DateTime.now().toLocal().toString().split('.')[0];
    final totalAmount = fare * passengers;

    final newTicket = TicketModel(
      ticketId: ticketId,
      userEmail: email.isEmpty ? "guest@gujaratmetro.in" : email,
      fromStation: fromStation,
      toStation: toStation,
      passengers: passengers,
      amount: totalAmount,
      journeyType: journeyType,
      timestamp: timestamp,
    );

    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=book_ticket"
        "&ticketId=${Uri.encodeComponent(ticketId)}"
        "&userEmail=${Uri.encodeComponent(newTicket.userEmail)}"
        "&fromStation=${Uri.encodeComponent(fromStation)}"
        "&toStation=${Uri.encodeComponent(toStation)}"
        "&passengers=$passengers"
        "&amount=$totalAmount"
        "&journeyType=${Uri.encodeComponent(journeyType)}"
        "&timestamp=${Uri.encodeComponent(timestamp)}"
        "&status=ACTIVE",
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      debugPrint("Book Ticket Google Sheets sync response: ${response.body}");
    } catch (e) {
      debugPrint("Book ticket sync error: $e");
    }

    return newTicket;
  }

  /// Fetches booked tickets from Google Sheets
  static Future<List<TicketModel>> fetchTickets(String email) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=get_tickets&email=${Uri.encodeComponent(email)}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['tickets'] != null && data['tickets'] is List) {
          return (data['tickets'] as List).map((t) => TicketModel.fromJson(t)).toList();
        }
      }
    } catch (e) {
      debugPrint("Fetch tickets API error: $e");
    }
    return [];
  }

  /// Updates User Profile in Google Sheets "Users" sheet
  static Future<bool> updateProfile(UserProfile profile) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=update_profile"
        "&email=${Uri.encodeComponent(profile.email)}"
        "&name=${Uri.encodeComponent(profile.name)}"
        "&mobile=${Uri.encodeComponent(profile.mobile)}"
        "&emergency=${Uri.encodeComponent(profile.emergencyContact)}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Update profile API error: $e");
    }
    return true;
  }

  /// Deletes user account from Google Sheets
  static Future<bool> deleteAccount(String email) async {
    try {
      final uri = Uri.parse(
        "$globalAppsScriptUrl?action=delete_account&email=${Uri.encodeComponent(email)}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Delete account API error: $e");
    }
    return true;
  }
}
