import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'app_state.dart';
import 'colors.dart';
import 'main_navigator.dart';
import 'otp_verify.dart';

class SignInScreen extends StatefulWidget {
  final bool redirectToBookTicket;

  const SignInScreen({super.key, this.redirectToBookTicket = false});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _acceptTerms = false;
  bool _acceptPromos = false;
  bool _isLoading = false;

  void _handleGetOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email address.")),
      );
      return;
    }

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please accept Terms and Conditions to proceed.")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final res = await ApiService.sendOtp(email);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (res['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Could not send OTP. Try again.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? 'OTP sent. Check Inbox and Spam.')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerificationScreen(
          email: email,
          redirectToBookTicket: widget.redirectToBookTicket,
        ),
      ),
    );
  }

  void _skipSignIn() {
    globalAppState.setGuestUser();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainTabNavigator()),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Terms & Conditions"),
        content: const SingleChildScrollView(
          child: Text(
            "1. TICKET VALIDITY: Mobile QR tickets are valid for entry within 180 minutes from generation or until the last train.\n\n"
            "2. NON-TRANSFERABLE: Mobile tickets are strictly non-refundable and non-transferable.\n\n"
            "3. PASSENGER CONDUCT: Passengers must carry a valid digital ticket. Traveling without a valid ticket incurs a penalty fine of up to ₹200 plus max fare.\n\n"
            "4. AUTOMATED FARE COLLECTION: Tap your digital QR code at automatic fare gates during entry and exit.",
            style: TextStyle(fontSize: 13, height: 1.5, color: MetroColors.textDark),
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

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Privacy Policy"),
        content: const SingleChildScrollView(
          child: Text(
            "1. DATA COLLECTION: We collect your email address solely for login identification, OTP verification, and ticket synchronization.\n\n"
            "2. GOOGLE SHEETS INTEGRATION: Booking data and verification logs are stored securely in your Google Sheets database.\n\n"
            "3. DATA SECURITY: Your information is never sold or shared with third parties.\n\n"
            "4. USER RIGHTS: You may update your account profile or request complete account deletion at any time from the app Profile menu.",
            style: TextStyle(fontSize: 13, height: 1.5, color: MetroColors.textDark),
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
    return Scaffold(
      backgroundColor: MetroColors.screenBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              SizedBox(
                width: 140,
                height: 140,
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.subway,
                    size: 80,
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

              // Sign In Card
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "SIGN IN",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            color: MetroColors.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline, color: MetroColors.textMuted, size: 22),
                          onPressed: () {
                            showAboutDialog(
                              context: context,
                              applicationName: "Gujarat Metro Rail",
                              applicationVersion: "v1.0.0",
                              applicationLegalese: "Official Metro Mobile App",
                            );
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    const SizedBox(height: 12),

                    // Email Input Box
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: MetroColors.borderGray, width: 1.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.email_outlined, color: MetroColors.primaryOrange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 15, color: MetroColors.textDark),
                              decoration: const InputDecoration(
                                hintText: "enter email address",
                                hintStyle: TextStyle(color: MetroColors.textMuted, fontSize: 14),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Terms Checkbox 1 (With Clickable Links)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _acceptTerms,
                            activeColor: MetroColors.primaryOrange,
                            onChanged: (val) => setState(() => _acceptTerms = val ?? false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 12, color: MetroColors.textDark, height: 1.4),
                              children: [
                                const TextSpan(text: "By providing your email address you have accepted "),
                                TextSpan(
                                  text: "Terms and Conditions",
                                  style: const TextStyle(
                                    color: MetroColors.primaryOrange,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  recognizer: TapGestureRecognizer()..onTap = () => _showTermsDialog(context),
                                ),
                                const TextSpan(text: " and "),
                                TextSpan(
                                  text: "Privacy Policy",
                                  style: const TextStyle(
                                    color: MetroColors.primaryOrange,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  recognizer: TapGestureRecognizer()..onTap = () => _showPrivacyPolicyDialog(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Terms Checkbox 2
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _acceptPromos,
                            activeColor: MetroColors.primaryOrange,
                            onChanged: (val) => setState(() => _acceptPromos = val ?? false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Ahmedabad Metro may keep you informed via personalized emails and messages about products and services",
                            style: TextStyle(fontSize: 12, color: MetroColors.textDark, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Get OTP Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: (_isLoading) ? null : _handleGetOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MetroColors.primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          "Get OTP",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Skip for now button
              TextButton(
                onPressed: _skipSignIn,
                child: const Text(
                  "Skip for now",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: MetroColors.textDark,
                    decoration: TextDecoration.underline,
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
