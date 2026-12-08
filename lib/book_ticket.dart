import 'package:flutter/material.dart';
import 'api_service.dart';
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
  double? _sheetFare;

  @override
  void initState() {
    super.initState();
    _updateFareFromSheet();
  }

  void _updateFareFromSheet() async {
    final fare = await ApiService.fetchFareFromSheet(_selectedFromStation, _selectedToStation, _journeyType);
    if (mounted && fare != null) {
      setState(() {
        _sheetFare = fare;
      });
    }
  }

  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active, color: MetroColors.primaryOrange),
            SizedBox(width: 10),
            Text("Service Alerts & News"),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("• Phase 2 Extension Open:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: MetroColors.primaryOrange)),
              Text("New metro service from Motera Stadium to GNLU and GIFT City is now fully operational!", style: TextStyle(fontSize: 12, height: 1.4)),
              Divider(height: 16),
              Text("• Special Match Service:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: MetroColors.primaryOrange)),
              Text("Extended train operations available up to 11:30 PM on Narendra Modi Stadium event days.", style: TextStyle(fontSize: 12, height: 1.4)),
              Divider(height: 16),
              Text("• Automatic Fare Discount:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: MetroColors.primaryOrange)),
              Text("Get 10% discount on all Return Journey mobile QR tickets.", style: TextStyle(fontSize: 12, height: 1.4)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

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
                        MaterialPageRoute(
                          builder: (context) => const SignInScreen(redirectToBookTicket: true),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MetroColors.primaryOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Login Here", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final baseFare = _sheetFare ?? FareService.calculateFare(
      _selectedFromStation,
      _selectedToStation,
      journeyType: "Single",
    );

    double unitFare = baseFare;
    if (_sheetFare == null && _journeyType == "Return Journey") {
      unitFare = (baseFare * 2) * 0.90;
    }

    final totalFare = unitFare * _passengerCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Ticket"),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, size: 26),
                onPressed: () => _showNotificationsDialog(context),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    "3",
                    style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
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
                  // 3 Journey Tabs (Single, Return, Group)
                  Row(
                    children: [
                      _buildJourneyTab(
                        title: "Single\nJourney",
                        icon: Icons.arrow_upward,
                        type: "Single Journey",
                        onTap: () {
                          setState(() {
                            _journeyType = "Single Journey";
                            _passengerCount = 1;
                          });
                          _updateFareFromSheet();
                        },
                      ),
                      _buildJourneyTab(
                        title: "Return\nJourney",
                        icon: Icons.swap_vert,
                        type: "Return Journey",
                        onTap: () {
                          setState(() {
                            _journeyType = "Return Journey";
                            if (_passengerCount > 6) _passengerCount = 1;
                          });
                          _updateFareFromSheet();
                        },
                      ),
                      _buildJourneyTab(
                        title: "Group\nJourney",
                        icon: Icons.groups_outlined,
                        type: "Group Journey",
                        onTap: () {
                          setState(() {
                            _journeyType = "Group Journey";
                            if (_passengerCount < 2) _passengerCount = 2;
                          });
                          _updateFareFromSheet();
                        },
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
                          if (val != null) {
                            setState(() => _selectedFromStation = val);
                            _updateFareFromSheet();
                          }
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
                          if (val != null) {
                            setState(() => _selectedToStation = val);
                            _updateFareFromSheet();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Passengers Count Stepper
                  const Text("No. of Passengers", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Decrement Button
                      GestureDetector(
                        onTap: () {
                          if (_journeyType == "Single Journey") {
                            return;
                          } else if (_journeyType == "Group Journey" && _passengerCount > 2) {
                            setState(() => _passengerCount--);
                          } else if (_journeyType == "Return Journey" && _passengerCount > 1) {
                            setState(() => _passengerCount--);
                          }
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: (_journeyType == "Single Journey" ||
                                    (_journeyType == "Group Journey" && _passengerCount <= 2) ||
                                    (_journeyType == "Return Journey" && _passengerCount <= 1))
                                ? Colors.grey.shade400
                                : MetroColors.primaryOrange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.remove, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "$_passengerCount",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 16),
                      // Increment Button
                      GestureDetector(
                        onTap: () {
                          if (_journeyType == "Single Journey") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Single Journey allows maximum 1 passenger. Select Group Journey for more."),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else if (_journeyType == "Return Journey" && _passengerCount < 6) {
                            setState(() => _passengerCount++);
                          } else if (_journeyType == "Group Journey" && _passengerCount < 50) {
                            setState(() => _passengerCount++);
                          }
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _journeyType == "Single Journey" ? Colors.grey.shade400 : MetroColors.primaryOrange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Total: ₹${totalFare.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: MetroColors.primaryOrange,
                            ),
                          ),
                          if (_journeyType == "Return Journey")
                            const Text(
                              "(10% Discount Applied)",
                              style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                            ),
                        ],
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
                  "Confirm Ticket",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyTab({
    required String title,
    required IconData icon,
    required String type,
    required VoidCallback onTap,
  }) {
    final isSelected = _journeyType == type;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? MetroColors.primaryOrange : MetroColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isSelected ? MetroColors.primaryOrange : MetroColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 2,
              color: isSelected ? MetroColors.primaryOrange : Colors.transparent,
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
    if (_selectedFromStation == _selectedToStation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Origin and Destination stations cannot be identical.")),
      );
      return;
    }

    final baseFare = _sheetFare ?? FareService.calculateFare(_selectedFromStation, _selectedToStation, journeyType: "Single");
    double unitFare = baseFare;
    if (_sheetFare == null && _journeyType == "Return Journey") {
      unitFare = (baseFare * 2) * 0.90;
    }
    final totalFare = unitFare * _passengerCount;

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
