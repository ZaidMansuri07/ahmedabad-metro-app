import 'dart:async';
import 'package:flutter/material.dart';
import 'colors.dart';
import 'train_status_service.dart';

/// Dashboard card showing, for both lines: next-train countdown,
/// last-train warning and current crowd level. Updates every 30 seconds.
class LiveStatusCard extends StatefulWidget {
  const LiveStatusCard({super.key});

  @override
  State<LiveStatusCard> createState() => _LiveStatusCardState();
}

class _LiveStatusCardState extends State<LiveStatusCard> {
  List<Map<String, String>> _timetable = const [];
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    TrainStatusService.loadTimetable().then((t) {
      if (mounted) setState(() => _timetable = t);
    });
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ew = TrainStatusService.statusFor(_timetable, "EW", _now);
    final ns = TrainStatusService.statusFor(_timetable, "NS", _now);
    final crowd = TrainStatusService.crowdLevel(_now);
    final anyWarning = ew.lastTrainSoon || ns.lastTrainSoon;

    final (crowdText, crowdColor, crowdIcon) = switch (crowd) {
      CrowdLevel.high => ("Peak hour: trains are crowded", Colors.red.shade600, Icons.groups),
      CrowdLevel.moderate => ("Moderate crowd right now", Colors.orange.shade700, Icons.group),
      CrowdLevel.low => ("Comfortable: low crowd now", Colors.green.shade700, Icons.person),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: anyWarning ? Border.all(color: Colors.red.shade300, width: 1.5) : null,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors, color: MetroColors.primaryOrange, size: 20),
              const SizedBox(width: 6),
              const Expanded(
                child: Text("Live Metro Status", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              Text(
                TrainStatusService.formatClock(_now.hour * 60 + _now.minute),
                style: const TextStyle(fontSize: 12, color: MetroColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _lineRow(ew, MetroColors.ewBlue),
          const SizedBox(height: 10),
          _lineRow(ns, MetroColors.nsRed),
          const Divider(height: 22),
          Row(
            children: [
              Icon(crowdIcon, color: crowdColor, size: 18),
              const SizedBox(width: 6),
              Text(crowdText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: crowdColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lineRow(TrainStatus s, Color color) {
    final warn = s.lastTrainSoon || !s.running;
    final big = s.running && s.minutesToNextTrain != null
        ? (s.minutesToNextTrain == 0 ? "Now" : "${s.minutesToNextTrain} min")
        : "--";
    return Row(
      children: [
        Container(width: 5, height: 38, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.lineName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (warn) Icon(Icons.warning_amber_rounded, size: 14, color: Colors.red.shade700),
                  if (warn) const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      warn ? s.message : "Every ${s.frequencyMinutes} min · Last train ${s.lastTrain}",
                      style: TextStyle(fontSize: 11, color: warn ? Colors.red.shade700 : MetroColors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(big, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const Text("next train", style: TextStyle(fontSize: 10, color: MetroColors.textMuted)),
          ],
        ),
      ],
    );
  }
}
