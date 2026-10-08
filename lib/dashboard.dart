import 'package:flutter/material.dart';
import 'app_state.dart';
import 'book_ticket.dart';
import 'colors.dart';
import 'fare_enquiry.dart';
import 'help.dart';
import 'journey_planner.dart';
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
                MaterialPageRoute(builder: (context) => const SignInScreen()),
              );
            },
            child: const Text("Sign In Now"),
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
                "Welcome to Metro Ahmedabad",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MetroColors.textDark,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Grid of Dashboard Features with Online Image / Graphic Icons
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 20,
              childAspectRatio: 0.82,
              children: [
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/3209/3209865.png",
                  fallbackIcon: Icons.qr_code_2,
                  label: "Book Ticket",
                  iconColor: Colors.teal,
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
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/1042/1042339.png",
                  fallbackIcon: Icons.confirmation_number_outlined,
                  label: "View Ticket",
                  iconColor: Colors.redAccent,
                  onTap: () {
                    final navState = context.findAncestorStateOfType<MainTabNavigatorState>();
                    if (navState != null) {
                      navState.onTabTapped(2);
                    } else {
                      _navigateToScreen(context, const ViewTicketsView());
                    }
                  },
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/2855/2855572.png",
                  fallbackIcon: Icons.subway_outlined,
                  label: "Fare Enquiry",
                  iconColor: Colors.blueAccent,
                  onTap: () => _navigateToScreen(context, const FareEnquiryView()),
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/3448/3448620.png",
                  fallbackIcon: Icons.format_list_bulleted,
                  label: "Station List",
                  iconColor: Colors.green,
                  onTap: () => _navigateToScreen(context, const StationListView()),
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/854/854878.png",
                  fallbackIcon: Icons.map_outlined,
                  label: "Metro Map",
                  iconColor: Colors.purple,
                  onTap: () => _navigateToScreen(context, const MetroMapView()),
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/2972/2972531.png",
                  fallbackIcon: Icons.access_time_outlined,
                  label: "Time Table",
                  iconColor: Colors.orange,
                  onTap: () => _navigateToScreen(context, const TimeTableView()),
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/1828/1828940.png",
                  fallbackIcon: Icons.help_outline,
                  label: "Help",
                  iconColor: Colors.indigo,
                  onTap: () => _navigateToScreen(context, const HelpView()),
                ),
                _buildGridImageItem(
                  context,
                  imageUrl: "https://cdn-icons-png.flaticon.com/512/1000/1000846.png",
                  fallbackIcon: Icons.alt_route,
                  label: "Journey Planner",
                  iconColor: Colors.deepOrange,
                  onTap: () => _navigateToScreen(context, const JourneyPlannerView()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridImageItem(
    BuildContext context, {
    required String imageUrl,
    required IconData fallbackIcon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(16),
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
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(fallbackIcon, size: 38, color: iconColor);
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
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
