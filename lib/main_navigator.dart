import 'package:flutter/material.dart';
import 'app_state.dart';
import 'book_ticket.dart';
import 'colors.dart';
import 'dashboard.dart';
import 'signin.dart';
import 'view_tickets.dart';

class MainTabNavigator extends StatefulWidget {
  final int initialIndex;

  const MainTabNavigator({super.key, this.initialIndex = 0});

  @override
  State<MainTabNavigator> createState() => MainTabNavigatorState();
}

class MainTabNavigatorState extends State<MainTabNavigator> {
  late int currentIndex;

  final List<Widget> _pages = const [
    DashboardView(),
    BookTicketView(),
    ViewTicketsView(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex == 1 && !globalAppState.isLoggedIn) {
      currentIndex = 0;
    } else {
      currentIndex = widget.initialIndex;
    }
  }

  void onTabTapped(int index) {
    // Intercept and strictly block Book Ticket tab if user is in Guest Mode (not logged in)
    if (index == 1 && !globalAppState.isLoggedIn) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Sign In Required"),
          content: const Text("You must Sign In with your email address to book metro tickets."),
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
      return;
    }

    setState(() => currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTabTapped,
          selectedItemColor: MetroColors.primaryOrange,
          unselectedItemColor: MetroColors.textMuted,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner_outlined),
              activeIcon: Icon(Icons.qr_code_scanner),
              label: 'Book Ticket',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined),
              activeIcon: Icon(Icons.confirmation_number),
              label: 'View Ticket',
            ),
          ],
        ),
      ),
    );
  }
}
