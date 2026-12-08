import 'package:flutter/material.dart';
import 'api_service.dart';
import 'app_state.dart';
import 'colors.dart';
import 'settings.dart';
import 'signin.dart';
import 'trip_insights.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = globalAppState.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Avatar Header
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 38,
                    backgroundColor: MetroColors.primaryOrange,
                    child: Icon(Icons.person, size: 45, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MetroColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.email.isEmpty ? "guest@gujaratmetro.in" : profile.email,
                    style: const TextStyle(fontSize: 13, color: MetroColors.textMuted),
                  ),
                  if (profile.mobile.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      profile.mobile,
                      style: const TextStyle(fontSize: 12, color: MetroColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Profile Options Card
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
              // Material gives the ListTiles a surface for their tap ripple
              // (fixes "ListTile background color or ink splashes may be invisible").
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                children: [
                  _buildProfileTile(
                    context,
                    icon: Icons.account_circle_outlined,
                    title: "Edit Account Profile",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditAccountView()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileTile(
                    context,
                    icon: Icons.eco_outlined,
                    title: "My Trip Insights",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TripInsightsView()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileTile(
                    context,
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsView()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileTile(
                    context,
                    icon: Icons.warning_amber_outlined,
                    title: "Disclaimer & Terms",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OfficialDisclaimerView()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileTile(
                    context,
                    icon: Icons.delete_outline,
                    title: "Account Deletion",
                    textColor: Colors.redAccent,
                    iconColor: Colors.redAccent,
                    onTap: () => _showAccountDeletionDialog(context),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileTile(
                    context,
                    icon: Icons.logout,
                    title: "SignOut",
                    onTap: () {
                      globalAppState.logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const SignInScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = MetroColors.primaryOrange,
    Color textColor = MetroColors.textDark,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textColor),
      ),
      trailing: const Icon(Icons.chevron_right, color: MetroColors.textMuted),
      onTap: onTap,
    );
  }

  void _showAccountDeletionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Account"),
        content: const Text(
          "Are you sure you want to delete your account? All your active tickets and personal data will be permanently removed from Google Sheets.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.deleteAccount(globalAppState.userProfile.email);
              globalAppState.logout();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Account successfully deleted.")),
                );
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}

class EditAccountView extends StatefulWidget {
  const EditAccountView({super.key});

  @override
  State<EditAccountView> createState() => _EditAccountViewState();
}

class _EditAccountViewState extends State<EditAccountView> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _emergencyController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = globalAppState.userProfile;
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
    _mobileController = TextEditingController(text: profile.mobile);
    _emergencyController = TextEditingController(text: profile.emergencyContact);
  }

  void _saveProfile() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final emergency = _emergencyController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name and Email cannot be empty.")),
      );
      return;
    }

    setState(() => _isSaving = true);
    globalAppState.updateProfileDetails(
      name: name,
      email: email,
      mobile: mobile,
      emergency: emergency,
    );

    await ApiService.updateProfile(globalAppState.userProfile);
    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Full Name", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: "Enter full name",
                ),
              ),
              const SizedBox(height: 16),

              const Text("Email Address", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: "Enter email address",
                ),
              ),
              const SizedBox(height: 16),

              const Text("Mobile Number", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: "Enter mobile number",
                ),
              ),
              const SizedBox(height: 16),

              const Text("Emergency Contact", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _emergencyController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: "Enter emergency helpline number",
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MetroColors.primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Changes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OfficialDisclaimerView extends StatelessWidget {
  const OfficialDisclaimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Disclaimer & Terms")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
            ],
          ),
          child: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Official Disclaimer & Terms of Use",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange),
                ),
                Divider(height: 20),
                Text(
                  "1. OFFICIAL METRO SERVICES:\nThis mobile application provides digital ticketing, route schedules, and station information for Gujarat Metro Rail Corporation (GMRC) Limited.\n\n"
                  "2. SCHEDULE & FARE ADJUSTMENTS:\nTrain schedules, station operations, and fare pricing are subject to operational adjustments by GMRC without prior notice during emergency repairs, security drills, or public holidays.\n\n"
                  "3. DIGITAL QR TICKET VALIDITY:\nMobile QR tickets are non-refundable and non-transferable. Digital tickets are valid for entry only up to 180 minutes from generation or until the last scheduled train, whichever is earlier.\n\n"
                  "4. PASSENGER RESPONSIBILITY:\nPassengers are required to carry a working mobile device with sufficient battery life to present their digital QR ticket at Automatic Fare Collection (AFC) entry and exit gates.\n\n"
                  "5. LIMITATION OF LIABILITY:\nGujarat Metro Rail Corporation is not liable for indirect losses resulting from train delays, mobile network outages, or device failure during transit.",
                  style: TextStyle(fontSize: 13, height: 1.6, color: MetroColors.textDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
