import 'package:flutter/material.dart';
import 'app_state.dart';
import 'book_ticket.dart';
import 'colors.dart';
import 'fare_enquiry.dart';
import 'help.dart';
import 'journey_planner.dart';
import 'live_status_card.dart';
import 'main_navigator.dart';
import 'metro_map.dart';
import 'profile.dart';
import 'signin.dart';
import 'station_list.dart';
import 'timetable.dart';
import 'view_tickets.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  void _navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _showSignInRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Sign In Required"),
        content: const Text("You must Sign In with your email address to access Book Ticket."),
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
                MaterialPageRoute(
                  builder: (context) => const SignInScreen(redirectToBookTicket: true),
                ),
              );
            },
            child: const Text("Login Here"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            // Welcome Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEAEA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                "Welcome to Gujarat Metro",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MetroColors.textDark,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live next-train countdown, last-train warning and crowd level
            const LiveStatusCard(),
            const SizedBox(height: 24),

            // Grid of Dashboard Features (Loads Local Asset Icons with Fallback)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 20,
              childAspectRatio: 0.82,
              children: [
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/book_ticket.png",
                  fallbackIcon: Icons.qr_code_2,
                  iconColor: Colors.teal,
                  label: "Book Ticket",
                  onTap: () {
                    if (!globalAppState.isLoggedIn) {
                      _showSignInRequiredDialog(context);
                      return;
                    }
                    final navState = context.findAncestorStateOfType<MainTabNavigatorState>();
                    if (navState != null) {
                      navState.onTabTapped(1);
                    } else {
                      _navigateToScreen(context, const BookTicketView());
                    }
                  },
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/view_ticket.png",
                  fallbackIcon: Icons.confirmation_number_outlined,
                  iconColor: Colors.redAccent,
                  label: "View Ticket",
                  onTap: () {
                    final navState = context.findAncestorStateOfType<MainTabNavigatorState>();
                    if (navState != null) {
                      navState.onTabTapped(2);
                    } else {
                      _navigateToScreen(context, const ViewTicketsView());
                    }
                  },
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/fare_enquiry.png",
                  fallbackIcon: Icons.subway_outlined,
                  iconColor: Colors.blueAccent,
                  label: "Fare Enquiry",
                  onTap: () => _navigateToScreen(context, const FareEnquiryView()),
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/station_list.png",
                  fallbackIcon: Icons.format_list_bulleted,
                  iconColor: Colors.green,
                  label: "Station List",
                  onTap: () => _navigateToScreen(context, const StationListView()),
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/metro_map.png",
                  fallbackIcon: Icons.map_outlined,
                  iconColor: Colors.purple,
                  label: "Metro Map",
                  onTap: () => _navigateToScreen(context, const MetroMapView()),
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/timetable.png",
                  fallbackIcon: Icons.access_time_outlined,
                  iconColor: Colors.orange,
                  label: "Time Table",
                  onTap: () => _navigateToScreen(context, const TimeTableView()),
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/help.png",
                  fallbackIcon: Icons.help_outline,
                  iconColor: Colors.indigo,
                  label: "Help",
                  onTap: () => _navigateToScreen(context, const HelpView()),
                ),
                _buildGridItem(
                  context,
                  assetPath: "assets/icons/journey_planner.png",
                  fallbackIcon: Icons.alt_route,
                  iconColor: Colors.deepOrange,
                  label: "Journey Planner",
                  onTap: () => _navigateToScreen(context, const JourneyPlannerView()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context, {
    required String assetPath,
    required IconData fallbackIcon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MetroColors.cardBg,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(fallbackIcon, size: 38, color: iconColor);
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MetroColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
