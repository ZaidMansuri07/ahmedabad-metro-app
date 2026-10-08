import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';
import 'payment_screen.dart';
import 'profile.dart';
import 'signin.dart';

class BookTicketView extends StatefulWidget {
  const BookTicketView({super.key});

  @override
  State<BookTicketView> createState() => _BookTicketViewState();
}

class _BookTicketViewState extends State<BookTicketView> {
  String _selectedFromStation = ewLineStations.first.name;
  String _selectedToStation = ewLineStations.last.name;
  int _passengerCount = 1;
  String _journeyType = "Single Journey";

  @override
  Widget build(BuildContext context) {
    if (!globalAppState.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Book Ticket"),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 70, color: MetroColors.primaryOrange),
                const SizedBox(height: 20),
                const Text(
                  "Sign In Required to Book Tickets",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Guest mode does not allow ticket purchasing. Please sign in with your email address to book mobile tickets.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: MetroColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignInScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MetroColors.primaryOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Sign In Now", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final fare = FareService.calculateFare(
      _selectedFromStation,
      _selectedToStation,
      journeyType: "Single",
    );
    final totalFare = fare * _passengerCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, size: 28),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Steps Progress Bar (Book -> Pay -> Ride)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: MetroColors.cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStepItem("Book", isActive: true, isDone: true),
                  _buildStepDivider(),
                  _buildStepItem("Pay", isActive: false, isDone: false),
                  _buildStepDivider(),
                  _buildStepItem("Ride", isActive: false, isDone: false),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Booking Card
            Container(
              decoration: BoxDecoration(
                color: MetroColors.cardBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Journey Type Toggle
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _journeyType = "Single Journey";
                            _passengerCount = 1;
                          }),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    size: 18,
                                    color: _journeyType == "Single Journey"
                                        ? MetroColors.primaryOrange
                                        : MetroColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Single Journey",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: _journeyType == "Single Journey"
                                          ? MetroColors.primaryOrange
                                          : MetroColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 2,
                                color: _journeyType == "Single Journey"
                                    ? MetroColors.primaryOrange
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _journeyType = "Group Journey";
                            _passengerCount = 10;
                          }),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.groups_outlined,
                                    size: 20,
                                    color: _journeyType == "Group Journey"
                                        ? MetroColors.primaryOrange
                                        : MetroColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Group Journey",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: _journeyType == "Group Journey"
                                          ? MetroColors.primaryOrange
                                          : MetroColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 2,
                                color: _journeyType == "Group Journey"
                                    ? MetroColors.primaryOrange
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Station From Dropdown
                  const Text("Station From", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFromStation,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(
                            value: s.name,
                            child: Text(s.name, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedFromStation = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Station To Dropdown
                  const Text("Station To", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedToStation,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(
                            value: s.name,
                            child: Text(s.name, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedToStation = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Passengers Count
                  const Text("No. of Passengers", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {
                          if (_journeyType == "Group Journey" && _passengerCount > 10) {
                            setState(() => _passengerCount--);
                          } else if (_journeyType == "Single Journey" && _passengerCount > 1) {
                            setState(() => _passengerCount--);
                          }
                        },
                        icon: const Icon(Icons.remove),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: MetroColors.textDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "$_passengerCount",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 16),
                      IconButton.filledTonal(
                        onPressed: () {
                          if (_passengerCount < 50) {
                            setState(() => _passengerCount++);
                          }
                        },
                        icon: const Icon(Icons.add),
                        style: IconButton.styleFrom(
                          backgroundColor: MetroColors.primaryOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "Total: ₹${totalFare.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: MetroColors.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Red Info Bullet Points
                  const Text(
                    "• Mobile Tickets are non-refundable and non-transferable.",
                    style: TextStyle(color: Colors.redAccent, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "• Before booking your ticket, kindly refer to the timetable.",
                    style: TextStyle(color: Colors.redAccent, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "• Mobile tickets are valid from origin station for entry only up to 180 minutes or until the last train, whichever is earlier.",
                    style: TextStyle(color: Colors.redAccent, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Confirm Ticket Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _proceedToPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MetroColors.primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  "Confirm Ticket & Pay",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(String title, {required bool isActive, required bool isDone}) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isDone ? MetroColors.primaryOrange : Colors.grey.shade300,
          child: Icon(
            isDone ? Icons.check : Icons.circle,
            size: 14,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
            color: isDone ? MetroColors.textDark : MetroColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider() {
    return Container(
      width: 30,
      height: 1.5,
      color: Colors.grey.shade300,
    );
  }

  void _proceedToPayment() {
    if (!globalAppState.isLoggedIn) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Authentication Required"),
          content: const Text("You must Sign In with your email address before booking metro tickets."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MetroColors.primaryOrange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                );
              },
              child: const Text("Sign In Now"),
            ),
          ],
        ),
      );
      return;
    }

    if (_selectedFromStation == _selectedToStation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Origin and Destination stations cannot be identical.")),
      );
      return;
    }

    final fare = FareService.calculateFare(_selectedFromStation, _selectedToStation);
    final totalFare = fare * _passengerCount;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentQrWindowScreen(
          fromStation: _selectedFromStation,
          toStation: _selectedToStation,
          passengers: _passengerCount,
          totalFare: totalFare,
          journeyType: _journeyType,
        ),
      ),
    );
  }
}
