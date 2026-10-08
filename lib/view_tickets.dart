import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';
import 'profile.dart';

class ViewTicketsView extends StatelessWidget {
  const ViewTicketsView({super.key});

  @override
  Widget build(BuildContext context) {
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
      body: globalAppState.userTickets.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.confirmation_number_outlined, size: 70, color: MetroColors.textMuted.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    "No Tickets Booked Yet",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Your active metro tickets will appear here.",
                    style: TextStyle(fontSize: 13, color: MetroColors.textMuted),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalAppState.userTickets.length,
              itemBuilder: (context, index) {
                final ticket = globalAppState.userTickets[index];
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
                                color: Colors.green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                ticket.status,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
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
                              "Passengers: ${ticket.passengers}",
                              style: const TextStyle(fontSize: 13, color: MetroColors.textDark),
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
