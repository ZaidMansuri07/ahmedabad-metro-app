import 'package:flutter/material.dart';
import 'api_service.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';
import 'route_service.dart';

// ============================================================================
// TRIP INSIGHTS
// Personal travel statistics built from the user's booking history in the
// Google Sheet: trips, money spent, distance and CO2 saved versus a car.
// ============================================================================

/// Average petrol car in India, kg CO2 per passenger-km.
const double carKgCo2PerKm = 0.17;

/// Ahmedabad Metro estimate, kg CO2 per passenger-km.
const double metroKgCo2PerKm = 0.03;

/// One tree absorbs roughly 21 kg of CO2 per year.
const double kgCo2PerTreeYear = 21.0;

class TripInsights {
  final int trips;
  final int passengerTrips;
  final double spent;
  final double distanceKm;
  final double co2SavedKg;
  final String? favouriteRoute;
  final int favouriteRouteCount;

  const TripInsights({
    required this.trips,
    required this.passengerTrips,
    required this.spent,
    required this.distanceKm,
    required this.co2SavedKg,
    required this.favouriteRoute,
    required this.favouriteRouteCount,
  });

  static TripInsights from(List<TicketModel> tickets) {
    var passengerTrips = 0;
    var spent = 0.0;
    var km = 0.0;
    final routeCounts = <String, int>{};

    for (final t in tickets) {
      final p = t.passengers < 1 ? 1 : t.passengers;
      passengerTrips += p;
      spent += t.amount;
      km += RouteService.distanceKm(t.fromStation, t.toStation) * p;
      final key = "${t.fromStation} → ${t.toStation}";
      routeCounts[key] = (routeCounts[key] ?? 0) + 1;
    }

    String? fav;
    var favCount = 0;
    routeCounts.forEach((route, count) {
      if (count > favCount) {
        fav = route;
        favCount = count;
      }
    });

    return TripInsights(
      trips: tickets.length,
      passengerTrips: passengerTrips,
      spent: spent,
      distanceKm: km,
      co2SavedKg: km * (carKgCo2PerKm - metroKgCo2PerKm),
      favouriteRoute: fav,
      favouriteRouteCount: favCount,
    );
  }
}

class TripInsightsView extends StatefulWidget {
  const TripInsightsView({super.key});

  @override
  State<TripInsightsView> createState() => _TripInsightsViewState();
}

class _TripInsightsViewState extends State<TripInsightsView> {
  bool _loading = true;
  List<TicketModel> _tickets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Loads booking history from the sheet and merges it with tickets booked in this session.
  Future<void> _load() async {
    setState(() => _loading = true);
    final email = globalAppState.userProfile.email;
    final fromSheet = globalAppState.isLoggedIn && email.isNotEmpty
        ? await ApiService.fetchTickets(email)
        : <TicketModel>[];

    final byId = <String, TicketModel>{};
    for (final t in fromSheet) {
      byId[t.ticketId] = t;
    }
    for (final t in globalAppState.userTickets) {
      byId[t.ticketId] = t;
    }

    // Keep the shared ticket list in sync so "View Ticket" also shows past bookings.
    for (final t in fromSheet) {
      if (!globalAppState.userTickets.any((x) => x.ticketId == t.ticketId)) {
        globalAppState.userTickets.add(t);
      }
    }

    if (mounted) {
      setState(() {
        _tickets = byId.values.toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Trip Insights"),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: MetroColors.primaryOrange))
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!globalAppState.isLoggedIn) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text("Sign in to see your travel statistics.", textAlign: TextAlign.center),
        ),
      );
    }
    final ins = TripInsights.from(_tickets);
    if (ins.trips == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            "No trips yet. Book your first ticket and your travel statistics will appear here.",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final trees = ins.co2SavedKg / kgCo2PerTreeYear;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Green impact banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.green.shade600, Colors.teal.shade400]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.eco, color: Colors.white),
                  SizedBox(width: 8),
                  Text("Your Green Impact", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "${ins.co2SavedKg.toStringAsFixed(1)} kg CO₂ saved",
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "compared with making the same trips by car. That's what ${trees < 1 ? trees.toStringAsFixed(2) : trees.toStringAsFixed(1)} tree${trees == 1 ? '' : 's'} absorb in a year.",
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _tile(Icons.confirmation_number_outlined, "${ins.trips}", "Tickets booked"),
            _tile(Icons.groups_outlined, "${ins.passengerTrips}", "Passenger trips"),
            _tile(Icons.currency_rupee, "₹${ins.spent.toStringAsFixed(0)}", "Total spent"),
            _tile(Icons.route, "${ins.distanceKm.toStringAsFixed(1)} km", "Distance travelled"),
          ],
        ),
        if (ins.favouriteRoute != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                const Icon(Icons.star, color: MetroColors.primaryOrange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Most travelled route", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                      Text(ins.favouriteRoute!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text("${ins.favouriteRouteCount} time${ins.favouriteRouteCount == 1 ? '' : 's'}",
                          style: const TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          "CO₂ estimate: car $carKgCo2PerKm kg/km vs metro $metroKgCo2PerKm kg/km per passenger. Distances follow the real route, including the change at Old High Court.",
          style: TextStyle(fontSize: 11, color: MetroColors.textMuted),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      );

  Widget _tile(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: MetroColors.primaryOrange),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12, color: MetroColors.textMuted)),
        ],
      ),
    );
  }
}
