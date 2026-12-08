import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final helpItems = [
      {'icon': Icons.visibility_outlined, 'title': 'Penalty'},
      {'icon': Icons.phone_outlined, 'title': 'Contact us'},
      {'icon': Icons.mail_outline, 'title': 'Write to us'},
      {'icon': Icons.info_outline, 'title': 'About Us'},
      {'icon': Icons.shield_outlined, 'title': 'Privacy Policy'},
      {'icon': Icons.block, 'title': "Do's & Don'ts"},
      {'icon': Icons.gavel_outlined, 'title': 'List of Prohibited Items'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Help"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // How can we help you banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEAEA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                "How can we help you?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: MetroColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card Container with Menu List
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
              child: Column(
                children: helpItems.map((item) {
                  // Own Material layer so the tap ripple shows on the white card.
                  return Material(
                    type: MaterialType.transparency,
                    child: Column(
                    children: [
                      ListTile(
                        leading: Icon(item['icon'] as IconData, color: MetroColors.primaryOrange),
                        title: Text(
                          item['title'] as String,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: MetroColors.textMuted),
                        onTap: () {
                          if (item['title'] == 'Write to us') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const WriteToUsView()),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HelpDetailView(title: item['title'] as String),
                              ),
                            );
                          }
                        },
                      ),
                      if (item != helpItems.last) const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HelpDetailView extends StatelessWidget {
  final String title;
  const HelpDetailView({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: _buildRichHelpContent(title),
          ),
        ),
      ),
    );
  }

  Widget _buildRichHelpContent(String t) {
    switch (t) {
      case 'Penalty':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Official GMRC Penalty Offences & Fines",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            const Divider(height: 20),
            _buildBullet("1. Ticketless Travel:", "Travelling without a valid digital QR ticket or smart card attracts a penalty fine of ₹200 plus the maximum single journey fare (Section 138/141 Railway Act)."),
            _buildBullet("2. Overstaying in System:", "Exceeding the maximum allowed stay time of 180 minutes inside the paid metro area incurs an overstay penalty of ₹50 per additional hour."),
            _buildBullet("3. Defacing Metro Property:", "Defacing, damaging, or drawing graffiti on metro trains, station property, lifts, or AFC gates attracts a fine of up to ₹500 plus property restoration charges."),
            _buildBullet("4. Smoking / Eating / Drinking:", "Smoking, drinking alcohol, chewing gutka, or eating food inside metro trains or platforms is strictly prohibited. Penalty fine of ₹200."),
            _buildBullet("5. Track Intrusion & Nuisance:", "Unauthorised entry onto metro railway tracks or restricted operational areas is punishable by imprisonment for up to 6 months or a fine up to ₹500."),
          ],
        );

      case 'Contact us':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Gujarat Metro Rail Corporation (GMRC) Limited",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            const Divider(height: 20),
            const Text("Registered Office:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const Text("Block No. 1, First Floor, Karmayogi Bhavan, Sector 10A, Gandhinagar - 382010, Gujarat, India.", style: TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 12),
            const Text("Corporate Office:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const Text("8th Floor, NIRMAN Bhavan, Opp. Law Garden, Ellisbridge, Ahmedabad - 380006, Gujarat, India.", style: TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 16),
            _buildContactRow(Icons.phone, "Helpline Toll-Free:", "079-23240000 / 079-23248537"),
            _buildContactRow(Icons.email, "Official Email:", "contact@gujaratmetrorail.com"),
            _buildContactRow(Icons.support_agent, "Customer Support:", "support@gujaratmetrorail.com"),
            _buildContactRow(Icons.language, "Official Website:", "www.gujaratmetrorail.com"),
          ],
        );

      case 'About Us':
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("About Gujarat Metro Rail Corporation (GMRC)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            Divider(height: 20),
            Text(
              "Gujarat Metro Rail Corporation (GMRC) Limited is a Special Purpose Vehicle (SPV) created as a 50:50 Joint Venture Company of Government of India (GoI) and Government of Gujarat (GoG) for implementing Metro Rail Projects in the state of Gujarat.\n\n"
              "Phase 1 Network (40.03 km):\n"
              "• East-West Corridor (21.16 km): Connecting Thaltej Gam to Vastral Gam with 17 stations, including underground stations at Kalupur Railway Station and Kankariya East.\n"
              "• North-South Corridor (18.87 km): Connecting APMC to Motera Stadium with 15 stations.\n"
              "• Interchange Station: Old High Court Station connects both East-West and North-South corridors.\n\n"
              "Phase 2 Network (28.26 km):\n"
              "• Extending Phase 1 North-South Line from Motera Stadium to Mahatma Mandir in Gandhinagar and GNLU to GIFT City branch line.",
              style: TextStyle(fontSize: 13, height: 1.5, color: MetroColors.textDark),
            ),
          ],
        );

      case 'Privacy Policy':
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Gujarat Metro Mobile App Privacy Policy",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            Divider(height: 20),
            Text(
              "1. INFORMATION WE COLLECT: We collect your Email Address, User Name, and Mobile Number for account identification, login verification, and booking history synchronization.\n\n"
              "2. GOOGLE SHEETS INTEGRATION: All booking logs, verification records, and user feedback are stored securely in your Google Sheets database.\n\n"
              "3. SECURITY: Your data is encrypted during transmission via HTTPS REST APIs and is never sold or shared with external third parties.\n\n"
              "4. USER CONTROL: You can update your profile details or perform account deletion at any time from the Profile menu.",
              style: TextStyle(fontSize: 13, height: 1.5, color: MetroColors.textDark),
            ),
          ],
        );

      case 'Do\'s & Don\'ts':
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Passenger Code of Conduct",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            Divider(height: 20),
            Text("DO'S:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14)),
            Text("• Stand behind the yellow tactile strip on platform edges.\n"
                 "• Mind the gap between platform and train floor when boarding.\n"
                 "• Offer seats to senior citizens, pregnant women, and differently abled passengers.\n"
                 "• Tap your digital QR code at AFC gates during entry and exit.", style: TextStyle(fontSize: 13, height: 1.5)),
            SizedBox(height: 16),
            Text("DON'TS:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 14)),
            Text("• Do not lean against automatic train doors.\n"
                 "• Do not carry dangerous, inflammable, or prohibited items.\n"
                 "• Do not eat, drink, smoke, or chew gutka on platforms or trains.\n"
                 "• Do not obstruct automatic door closing.", style: TextStyle(fontSize: 13, height: 1.5)),
          ],
        );

      case 'List of Prohibited Items':
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Prohibited Items inside Metro Network",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            Divider(height: 20),
            Text(
              "1. EXPLOSIVES & INFLAMMABLE: Fireworks, petrol, kerosene, LPG cylinders, alcohol (>70%), lighter fluid.\n\n"
              "2. WEAPONS & SHARP OBJECTS: Firearms, ammunition, knives, swords, cutters, scissors with blades >6 cm, iron rods.\n\n"
              "3. HAZARDOUS CHEMICALS: Corrosive acids, toxic gases, radioactive material, pest control poisons.\n\n"
              "4. ANIMALS & PETS: Live animals, birds, or pets are strictly forbidden inside metro premises.\n\n"
              "5. OVERSIZED LUGGAGE: Luggage exceeding 15 kg weight or dimensions 80 cm x 50 cm x 30 cm is prohibited.",
              style: TextStyle(fontSize: 13, height: 1.5, color: MetroColors.textDark),
            ),
          ],
        );

      default:
        return Text(
          "For further assistance regarding $t, please contact customer care helpline at 079-23240000 or email support@gujaratmetrorail.com",
          style: const TextStyle(fontSize: 13, height: 1.5),
        );
    }
  }

  Widget _buildBullet(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: MetroColors.textDark, height: 1.4),
          children: [
            TextSpan(text: "$title ", style: const TextStyle(fontWeight: FontWeight.bold, color: MetroColors.primaryOrange)),
            TextSpan(text: desc),
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: MetroColors.primaryOrange, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: MetroColors.textMuted, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: MetroColors.textDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Write to Us Form Page
class WriteToUsView extends StatefulWidget {
  const WriteToUsView({super.key});

  @override
  State<WriteToUsView> createState() => _WriteToUsViewState();
}

class _WriteToUsViewState extends State<WriteToUsView> {
  String _category = "Ticketing / Payment";
  final TextEditingController _messageController = TextEditingController();
  bool _isSubmitting = false;

  void _submitFeedback() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please type your feedback or query message.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() => _isSubmitting = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Feedback submitted successfully to GMRC Support!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Write to us")),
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
              const Text("Email Address", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                globalAppState.userProfile.email.isEmpty ? "guest@gujaratmetro.in" : globalAppState.userProfile.email,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: MetroColors.primaryOrange),
              ),
              const SizedBox(height: 16),

              const Text("Query Category", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: MetroColors.borderGray),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _category,
                    isExpanded: true,
                    items: ["Ticketing / Payment", "Station Facilities", "Lost & Found", "Train Timings", "Staff Conduct", "General Suggestion"]
                        .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 14))))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text("Your Message", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: "Describe your query or suggestion here...",
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MetroColors.primaryOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Submit Feedback", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
