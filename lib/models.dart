import 'dart:math';

class Station {
  final String id;
  final String name;
  final String line; // "EW" or "NS"
  final int sequence;
  final double distanceKm;
  final bool isInterchange;

  const Station({
    required this.id,
    required this.name,
    required this.line,
    required this.sequence,
    required this.distanceKm,
    this.isInterchange = false,
  });
}

class TicketModel {
  final String ticketId;
  final String userEmail;
  final String fromStation;
  final String toStation;
  final int passengers;
  final double amount;
  final String journeyType; // Single or Group
  final String timestamp;
  final String status;

  TicketModel({
    required this.ticketId,
    required this.userEmail,
    required this.fromStation,
    required this.toStation,
    required this.passengers,
    required this.amount,
    required this.journeyType,
    required this.timestamp,
    this.status = "ACTIVE",
  });

  Map<String, dynamic> toJson() => {
        'ticketId': ticketId,
        'userEmail': userEmail,
        'fromStation': fromStation,
        'toStation': toStation,
        'passengers': passengers,
        'amount': amount,
        'journeyType': journeyType,
        'timestamp': timestamp,
        'status': status,
      };

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      ticketId: json['ticketId'] ?? 'GMRC${Random().nextInt(89999) + 10000}',
      userEmail: json['userEmail'] ?? '',
      fromStation: json['fromStation'] ?? '',
      toStation: json['toStation'] ?? '',
      passengers: int.tryParse(json['passengers']?.toString() ?? '1') ?? 1,
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
      journeyType: json['journeyType'] ?? 'Single Journey',
      timestamp: json['timestamp'] ?? DateTime.now().toString(),
      status: json['status'] ?? 'ACTIVE',
    );
  }
}

class UserProfile {
  String name;
  String email;
  String mobile;
  String emergencyContact;

  UserProfile({
    required this.name,
    required this.email,
    required this.mobile,
    this.emergencyContact = "+91 9876543210",
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'mobile': mobile,
        'emergencyContact': emergencyContact,
      };
}
