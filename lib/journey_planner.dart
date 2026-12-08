import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';
import 'route_service.dart';
import 'train_status_service.dart';

class JourneyPlannerView extends StatefulWidget {
  const JourneyPlannerView({super.key});

  @override
  State<JourneyPlannerView> createState() => _JourneyPlannerViewState();
}

class _JourneyPlannerViewState extends State<JourneyPlannerView> {
  String _origin = ewLineStations.first.name;
  String _destination = nsLineStations.last.name;
  bool _calculated = false;
  List<Map<String, String>> _timetable = [];

  @override
  void initState() {
    super.initState();
    TrainStatusService.loadTimetable().then((t) {
      if (mounted) setState(() => _timetable = t);
    });
  }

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
              _buildResultCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final plan = RouteService.plan(_origin, _destination);
    final cardDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
      ],
    );

    if (plan.legs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: cardDecoration,
        child: const Text("Origin and destination are the same. Please pick two different stations."),
      );
    }

    final firstLeg = plan.legs.first;
    final status = TrainStatusService.statusFor(
      _timetable.isEmpty ? const [] : _timetable,
      firstLeg.line,
      DateTime.now(),
    );
    final fare = FareService.calculateFare(_origin, _destination);

    final rows = <Widget>[];
    for (var i = 0; i < plan.legs.length; i++) {
      final leg = plan.legs[i];
      final color = leg.line == "EW" ? MetroColors.ewBlue : MetroColors.nsRed;
      if (i == 0) {
        rows.add(_buildRouteRow(Icons.my_location, "Board at", leg.from.name, MetroColors.primaryOrange));
      } else {
        rows.add(_buildRouteRow(
          Icons.swap_calls,
          "Change line at",
          "$interchangeStationName  (walk to ${leg.lineName} platform, ~$interchangeMinutes min)",
          MetroColors.primaryOrange,
        ));
      }
      rows.add(Padding(
        padding: const EdgeInsets.only(left: 10, top: 6, bottom: 6),
        child: Row(
          children: [
            Container(width: 3, height: 34, color: color),
            const SizedBox(width: 19),
            Expanded(
              child: Text(
                "${leg.lineName} towards ${leg.towards}\n${leg.stops} stop${leg.stops == 1 ? '' : 's'} · ${leg.distanceKm.toStringAsFixed(1)} km",
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ));
    }
    rows.add(_buildRouteRow(Icons.location_on, "Exit at", plan.legs.last.to.name, MetroColors.nsRed));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Route Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(height: 20),
          ...rows,
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat(Icons.timer_outlined, "~${plan.estimatedMinutes} min", "Travel time"),
              _stat(Icons.route, "${plan.distanceKm.toStringAsFixed(1)} km", "${plan.totalStops} stops"),
              _stat(Icons.currency_rupee, fare.toStringAsFixed(0), "Fare"),
            ],
          ),
          const SizedBox(height: 16),
          _buildLiveStatus(status),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: MetroColors.primaryOrange, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 11, color: MetroColors.textMuted)),
      ],
    );
  }

  Widget _buildLiveStatus(TrainStatus status) {
    final warn = status.lastTrainSoon || !status.running;
    final bg = warn ? Colors.red.shade50 : Colors.green.shade50;
    final fg = warn ? Colors.red.shade700 : Colors.green.shade700;
    final crowdText = switch (status.crowd) {
      CrowdLevel.high => "Crowded (peak hour)",
      CrowdLevel.moderate => "Moderate crowd",
      CrowdLevel.low => "Comfortable",
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(warn ? Icons.warning_amber_rounded : Icons.train, color: fg, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(status.message, style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "${status.lineName}: trains every ${status.frequencyMinutes} min · Last train ${status.lastTrain} · $crowdText",
            style: const TextStyle(fontSize: 12, color: MetroColors.textMuted),
          ),
        ],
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
