import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'app_state.dart';
import 'colors.dart';
import 'main_navigator.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final bool redirectToBookTicket;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.redirectToBookTicket = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  int _resendCounter = 58;
  Timer? _timer;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _resendCounter = 58;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCounter > 0) {
        setState(() => _resendCounter--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter 4-digit OTP code.")),
      );
      return;
    }

    setState(() => _isVerifying = true);
    final error = await ApiService.verifyOtp(widget.email, otp);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (error == null) {
      globalAppState.setUser(widget.email);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MainTabNavigator(
            initialIndex: widget.redirectToBookTicket ? 1 : 0,
          ),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  void _resendOtp() async {
    if (_resendCounter > 0) return;
    _startTimer();
    final res = await ApiService.sendOtp(widget.email);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? "OTP Resent successfully!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MetroColors.screenBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              SizedBox(
                width: 120,
                height: 120,
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.subway,
                    size: 70,
                    color: MetroColors.primaryOrange,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "આપણી મેટ્રો",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: MetroColors.primaryOrange,
                ),
              ),
              const SizedBox(height: 30),

              // OTP Card
              Container(
                decoration: BoxDecoration(
                  color: MetroColors.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "VERIFY YOUR EMAIL ADDRESS",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: MetroColors.textDark,
                      ),
                    ),
                    const Divider(height: 20),
                    const SizedBox(height: 8),
                    Text(
                      "A 4 digit otp has sent to ${widget.email}",
                      style: const TextStyle(fontSize: 13, color: MetroColors.textMuted),
                    ),
                    const SizedBox(height: 20),

                    // OTP Input Field
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: MetroColors.primaryOrange.withValues(alpha: 0.6), width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 10),
                        decoration: const InputDecoration(
                          hintText: "enter otp",
                          counterText: "",
                          hintStyle: TextStyle(
                            color: MetroColors.textMuted,
                            fontSize: 16,
                            letterSpacing: 1,
                            fontWeight: FontWeight.normal,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Center(
                      child: Column(
                        children: [
                          Text(
                            _resendCounter > 0 ? "Resend after $_resendCounter sec" : "Did not receive OTP?",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: MetroColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _resendCounter == 0 ? _resendOtp : null,
                            child: Text(
                              "Resend OTP",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _resendCounter == 0 ? MetroColors.primaryOrange : MetroColors.textMuted,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Verify / Next Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MetroColors.primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          "Next",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
