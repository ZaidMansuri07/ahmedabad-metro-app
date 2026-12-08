import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app_state.dart';
import 'colors.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  void _toggleLocationPermission(bool enable) async {
    if (enable) {
      final status = await Permission.location.request();
      if (status.isGranted) {
        globalAppState.setLocationEnabled(true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location permission granted!")),
          );
        }
      } else {
        globalAppState.setLocationEnabled(false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location permission was denied.")),
          );
        }
      }
    } else {
      globalAppState.setLocationEnabled(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Preferences & Permissions",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: MetroColors.textDark),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MetroColors.borderGray),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              // Material layer so the switch tiles' tap ripple shows on the white card.
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: MetroColors.primaryOrange,
                    title: const Text("Promotional Messages & Alerts", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text("Receive personalized metro offers and service updates", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                    value: globalAppState.promoMessagesEnabled,
                    onChanged: (val) => globalAppState.setPromoMessages(val),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    activeTrackColor: MetroColors.primaryOrange,
                    title: const Text("Location Services", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text("Enable GPS location to find nearest metro station", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                    value: globalAppState.locationEnabled,
                    onChanged: _toggleLocationPermission,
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
}
