import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';
import 'profile.dart';

class ViewTicketsView extends StatefulWidget {
  const ViewTicketsView({super.key});

  @override
  State<ViewTicketsView> createState() => _ViewTicketsViewState();
}

class _ViewTicketsViewState extends State<ViewTicketsView> {
  int _activeTab = 0; // 0: Active Trips, 1: Past Trips
  String _sortOption = "Newest First";
  String _searchQuery = "";

  List<TicketModel> _getFilteredTickets() {
    List<TicketModel> list = [...globalAppState.userTickets];

    if (_activeTab == 0) {
      list = list.where((t) => t.status == "ACTIVE").toList();
    } else {
      list = list.where((t) => t.status != "ACTIVE" || globalAppState.userTickets.indexOf(t) > 0).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((t) =>
        t.fromStation.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        t.toStation.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        t.ticketId.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    if (_sortOption == "Newest First") {
      // Keep natural order or sort by timestamp
    } else if (_sortOption == "Oldest First") {
      list = list.reversed.toList();
    } else if (_sortOption == "Highest Fare") {
      list.sort((a, b) => b.amount.compareTo(a.amount));
    } else if (_sortOption == "Lowest Fare") {
      list.sort((a, b) => a.amount.compareTo(b.amount));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tickets = _getFilteredTickets();

    return Scaffold(
      appBar: AppBar(
        title: const Text("View Ticket"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, size: 28),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView()));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Active Trips / Past Trips Segmented Control Slider
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _activeTab == 0 ? MetroColors.primaryOrange : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Active Trips",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _activeTab == 0 ? Colors.white : MetroColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _activeTab == 1 ? MetroColors.primaryOrange : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Past Trips",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _activeTab == 1 ? Colors.white : MetroColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Controls Bar for Past Trips (Search & Sort)
          if (_activeTab == 1) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: MetroColors.borderGray),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: const InputDecoration(
                          hintText: "Search station or ticket ID...",
                          hintStyle: TextStyle(fontSize: 12),
                          icon: Icon(Icons.search, size: 18, color: MetroColors.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: MetroColors.borderGray),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _sortOption,
                        style: const TextStyle(fontSize: 12, color: MetroColors.textDark, fontWeight: FontWeight.bold),
                        items: ["Newest First", "Oldest First", "Highest Fare", "Lowest Fare"]
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _sortOption = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Ticket List View
          Expanded(
            child: tickets.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.confirmation_number_outlined, size: 70, color: MetroColors.textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        Text(
                          _activeTab == 0 ? "No Active Tickets Found" : "No Past Tickets Found",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _activeTab == 0 ? "Book a ticket to see active QR trips here." : "Your past journey history will appear here.",
                          style: const TextStyle(fontSize: 13, color: MetroColors.textMuted),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => QrTicketModal(ticket: ticket),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: MetroColors.cardBg,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: MetroColors.primaryOrange.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      ticket.ticketId,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: MetroColors.primaryOrange,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (_activeTab == 0 ? Colors.green : Colors.grey).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _activeTab == 0 ? "ACTIVE" : "COMPLETED",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _activeTab == 0 ? Colors.green : Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("FROM", style: TextStyle(fontSize: 11, color: MetroColors.textMuted)),
                                        Text(
                                          ticket.fromStation,
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.east, color: MetroColors.primaryOrange),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text("TO", style: TextStyle(fontSize: 11, color: MetroColors.textMuted)),
                                        Text(
                                          ticket.toStation,
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Passengers: ${ticket.passengers} | ${ticket.journeyType}",
                                    style: const TextStyle(fontSize: 12, color: MetroColors.textDark),
                                  ),
                                  Text(
                                    "Amount: ₹${ticket.amount.toStringAsFixed(0)}",
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: MetroColors.primaryOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class QrTicketModal extends StatelessWidget {
  final TicketModel ticket;

  const QrTicketModal({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "GUJARAT METRO DIGITAL TICKET",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: MetroColors.primaryOrange,
              ),
            ),
            const Divider(height: 20),
            Text(
              "${ticket.fromStation} → ${ticket.toStation}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Passengers: ${ticket.passengers} | Fare: ₹${ticket.amount.toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 13, color: MetroColors.textMuted),
            ),
            const SizedBox(height: 20),

            // Scannable Vector QR Code via qr_flutter
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: MetroColors.primaryOrange, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: "TICKET:${ticket.ticketId}:${ticket.fromStation}:${ticket.toStation}",
                version: QrVersions.auto,
                size: 180.0,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: MetroColors.primaryOrange,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ticket.ticketId,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const SizedBox(height: 4),
            const Text(
              "Scan this QR code at automatic fare collection gates.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: MetroColors.textMuted),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
