import 'package:flutter/material.dart';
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
                  return Column(
                    children: [
                      ListTile(
                        leading: Icon(item['icon'] as IconData, color: MetroColors.primaryOrange),
                        title: Text(
                          item['title'] as String,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: MetroColors.textMuted),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HelpDetailView(title: item['title'] as String),
                            ),
                          );
                        },
                      ),
                      if (item != helpItems.last) const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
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
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Text(
              _getHelpContent(title),
              style: const TextStyle(fontSize: 14, height: 1.6, color: MetroColors.textDark),
            ),
          ),
        ),
      ),
    );
  }

  String _getHelpContent(String t) {
    switch (t) {
      case 'Penalty':
        return "1. Traveling without a valid ticket: Fine up to ₹200 plus max fare.\n2. Overstaying in system (>180 mins): ₹50/hour.\n3. Defacing Metro property: Fine up to ₹500.\n4. Smoking / Eating / Drinking inside train: ₹200 penalty.";
      case 'Contact us':
        return "Gujarat Metro Rail Corporation (GMRC) Limited\nHelpline: 079-23240000\nEmail: contact@gujaratmetrorail.com\nWebsite: www.gujaratmetrorail.com";
      case 'About Us':
        return "Gujarat Metro Rail Corporation (GMRC) Ltd is a 50:50 Joint Venture Company of Government of India and Government of Gujarat for Phase 1 & Phase 2 Metro rail projects connecting Ahmedabad and Gandhinagar.";
      case 'Do\'s & Don\'ts':
        return "DO's:\n• Stand behind yellow line on platform.\n• Offer seats to senior citizens and differently abled passengers.\n• Mind the gap between train and platform.\n\nDON'TS:\n• Do not carry prohibited inflammable items.\n• Do not lean against train doors.";
      default:
        return "For further assistance regarding $t, please contact customer care at 079-23240000 or email support@gujaratmetrorail.com";
    }
  }
}
