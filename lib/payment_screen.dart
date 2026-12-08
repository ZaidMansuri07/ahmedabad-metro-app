import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'api_service.dart';
import 'app_state.dart';
import 'colors.dart';
import 'main_navigator.dart';

/// Screen 1: Real Scannable Payment QR Window Screen
class PaymentQrWindowScreen extends StatelessWidget {
  final String fromStation;
  final String toStation;
  final int passengers;
  final double totalFare;
  final String journeyType;

  const PaymentQrWindowScreen({
    super.key,
    required this.fromStation,
    required this.toStation,
    required this.passengers,
    required this.totalFare,
    required this.journeyType,
  });

  @override
  Widget build(BuildContext context) {
    // Demo payment: this QR is deliberately NOT a real upi:// link, so no UPI app
    // can send real money to a made-up account. A real app would get this
    // from a payment gateway (e.g. Razorpay) with the operator's merchant ID.
    final upiPayload =
        "DEMO-PAYMENT | Gujarat Metro student project | Amount: INR ${totalFare.toStringAsFixed(2)} | $fromStation to $toStation";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment QR Window"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Amount Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MetroColors.lightOrangeBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MetroColors.primaryOrange.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Text(
                    "Total Amount to Pay",
                    style: TextStyle(fontSize: 14, color: MetroColors.textMuted, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "₹${totalFare.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: MetroColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$fromStation → $toStation ($passengers ${passengers > 1 ? 'Passengers' : 'Passenger'})",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Scannable Real QR Payment Window
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    "SCAN QR CODE TO PAY",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: MetroColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Demo payment for this student project: no real money is charged. Tap the QR or the button below to continue.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: MetroColors.textMuted),
                  ),
                  const SizedBox(height: 20),

                  // Real Scannable UPI QR Code generated via qr_flutter
                  GestureDetector(
                    onTap: () => _openPaymentGateway(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: MetroColors.primaryOrange, width: 2),
                      ),
                      child: QrImageView(
                        data: upiPayload,
                        version: QrVersions.auto,
                        size: 200.0,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: MetroColors.primaryOrange,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.green),
                      SizedBox(width: 6),
                      Text(
                        "Simulated payment (demo mode)",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Pay Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _openPaymentGateway(context),
                icon: const Icon(Icons.payment, color: Colors.white),
                label: Text(
                  "Pay ₹${totalFare.toStringAsFixed(0)}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MetroColors.primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPaymentGateway(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentGateProcessingWindow(
          fromStation: fromStation,
          toStation: toStation,
          passengers: passengers,
          totalFare: totalFare,
          journeyType: journeyType,
        ),
      ),
    );
  }
}

/// Screen 2: Payment Gate Processing Window (Simulates real UPI/Card approval)
class PaymentGateProcessingWindow extends StatefulWidget {
  final String fromStation;
  final String toStation;
  final int passengers;
  final double totalFare;
  final String journeyType;

  const PaymentGateProcessingWindow({
    super.key,
    required this.fromStation,
    required this.toStation,
    required this.passengers,
    required this.totalFare,
    required this.journeyType,
  });

  @override
  State<PaymentGateProcessingWindow> createState() => _PaymentGateProcessingWindowState();
}

class _PaymentGateProcessingWindowState extends State<PaymentGateProcessingWindow> {
  String _selectedMethod = "Google Pay / PhonePe (UPI)";
  bool _isProcessing = false;
  bool _isSuccess = false;

  void _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    // Simulated short bank gateway network delay (1.8 seconds)
    await Future.delayed(const Duration(milliseconds: 1800));

    // Save ticket to Google Sheets via ApiService
    final ticket = await ApiService.bookTicket(
      email: globalAppState.userProfile.email,
      fromStation: widget.fromStation,
      toStation: widget.toStation,
      passengers: widget.passengers,
      fare: widget.totalFare / widget.passengers,
      journeyType: widget.journeyType,
    );

    if (ticket != null) {
      globalAppState.addTicket(ticket);
    }

    if (mounted) {
      setState(() {
        _isProcessing = false;
        _isSuccess = true;
      });

      // Brief success check display then redirect
      await Future.delayed(const Duration(milliseconds: 1200));

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainTabNavigatorRedirect()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MetroColors.screenBg,
      appBar: AppBar(
        title: const Text("Payment Gateway (Demo)"),
      ),
      body: _isSuccess
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Payment Successful!",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹${widget.totalFare.toStringAsFixed(0)} Paid via $_selectedMethod",
                    style: const TextStyle(fontSize: 14, color: MetroColors.textMuted),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Redirecting to View Ticket...",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: MetroColors.primaryOrange),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Payment Header Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: MetroColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("AMOUNT TO PAY", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                        const SizedBox(height: 4),
                        Text(
                          "₹${widget.totalFare.toStringAsFixed(0)}",
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange),
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Journey: ${widget.fromStation} → ${widget.toStation}",
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "Select Payment Method",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: MetroColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildPaymentOption("Google Pay / PhonePe (UPI)", Icons.qr_code),
                        const Divider(height: 1),
                        _buildPaymentOption("Credit / Debit Card", Icons.credit_card),
                        const Divider(height: 1),
                        _buildPaymentOption("Net Banking", Icons.account_balance),
                        const Divider(height: 1),
                        _buildPaymentOption("Paytm Wallet", Icons.account_balance_wallet),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Pay Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MetroColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isProcessing
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                ),
                                SizedBox(width: 12),
                                Text("Processing Payment...", style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            )
                          : Text(
                              "PAY ₹${widget.totalFare.toStringAsFixed(0)} NOW",
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPaymentOption(String title, IconData icon) {
    final isSelected = _selectedMethod == title;
    // Own Material layer so the tap ripple shows on the white card.
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        leading: Icon(icon, color: isSelected ? MetroColors.primaryOrange : MetroColors.textMuted),
        title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: MetroColors.primaryOrange)
            : const Icon(Icons.radio_button_unchecked, color: MetroColors.textMuted),
        onTap: () => setState(() => _selectedMethod = title),
      ),
    );
  }
}

class MainTabNavigatorRedirect extends StatelessWidget {
  const MainTabNavigatorRedirect({super.key});

  @override
  Widget build(BuildContext context) {
    // Index 2 = "View Ticket" tab, so the new ticket is shown right after paying.
    return const MainTabNavigator(initialIndex: 2);
  }
}
