import 'package:flutter/material.dart';
import 'colors.dart';

class TimeTableView extends StatelessWidget {
  const TimeTableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Time Table"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTimeCard(
            title: "East-West Corridor (EW Line)",
            color: MetroColors.ewBlue,
            firstTrain: "06:20 AM",
            lastTrain: "10:00 PM",
            frequency: "Every 10 - 15 Mins",
          ),
          const SizedBox(height: 16),
          _buildTimeCard(
            title: "North-South Corridor (NS Line)",
            color: MetroColors.nsRed,
            firstTrain: "06:20 AM",
            lastTrain: "10:00 PM",
            frequency: "Every 10 - 15 Mins",
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard({
    required String title,
    required Color color,
    required String firstTrain,
    required String lastTrain,
    required String frequency,
  }) {
    return Container(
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
          Row(
            children: [
              Container(width: 4, height: 20, color: color),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("First Train", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                  const SizedBox(height: 4),
                  Text(firstTrain, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text("Last Train", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                  const SizedBox(height: 4),
                  Text(lastTrain, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: MetroColors.primaryOrange),
              const SizedBox(width: 6),
              Text("Frequency: $frequency", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
