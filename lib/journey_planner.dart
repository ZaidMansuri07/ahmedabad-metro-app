import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';

class JourneyPlannerView extends StatefulWidget {
  const JourneyPlannerView({super.key});

  @override
  State<JourneyPlannerView> createState() => _JourneyPlannerViewState();
}

class _JourneyPlannerViewState extends State<JourneyPlannerView> {
  String _origin = ewLineStations.first.name;
  String _destination = nsLineStations.last.name;
  bool _calculated = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Journey Planner"),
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Origin Station", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _origin,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(value: s.name, child: Text(s.name));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _origin = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text("Destination Station", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _destination,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(value: s.name, child: Text(s.name));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _destination = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => setState(() => _calculated = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MetroColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Plan Journey", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            if (_calculated) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                    const Text(
                      "Route Details",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 20),
                    _buildRouteRow(Icons.my_location, "Board at", _origin, MetroColors.primaryOrange),
                    const SizedBox(height: 12),
                    _buildRouteRow(
                      Icons.swap_calls,
                      "Interchange",
                      "Old High Court Station (Switch EW <-> NS)",
                      MetroColors.ewBlue,
                    ),
                    const SizedBox(height: 12),
                    _buildRouteRow(Icons.location_on, "Exit at", _destination, MetroColors.nsRed),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Est. Travel Time: 32 mins", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          "Fare: ₹${FareService.calculateFare(_origin, _destination).toStringAsFixed(0)}",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: MetroColors.primaryOrange),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRouteRow(IconData icon, String label, String station, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: MetroColors.textMuted)),
              Text(station, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
