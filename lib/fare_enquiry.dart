import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';
import 'models.dart';

class FareEnquiryView extends StatefulWidget {
  const FareEnquiryView({super.key});

  @override
  State<FareEnquiryView> createState() => _FareEnquiryViewState();
}

class _FareEnquiryViewState extends State<FareEnquiryView> {
  String _fromStation = ewLineStations.first.name;
  String _toStation = ewLineStations[5].name;
  String _journeyType = "Single";
  double? _calculatedFare;

  void _getFare() {
    setState(() {
      _calculatedFare = FareService.calculateFare(_fromStation, _toStation, journeyType: _journeyType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fare Enquiry"),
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Station From", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _fromStation,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(
                            value: s.name,
                            child: Text(s.name, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _fromStation = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text("Station To", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: MetroColors.borderGray),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _toStation,
                        isExpanded: true,
                        items: allStations.map((Station s) {
                          return DropdownMenuItem<String>(
                            value: s.name,
                            child: Text(s.name, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _toStation = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text("Journey Type", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => setState(() => _journeyType = "Single"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _journeyType == "Single" ? MetroColors.primaryOrange : Colors.grey.shade200,
                          foregroundColor: _journeyType == "Single" ? Colors.white : MetroColors.textDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Single"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => setState(() => _journeyType = "Return"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _journeyType == "Return" ? MetroColors.primaryOrange : Colors.grey.shade200,
                          foregroundColor: _journeyType == "Return" ? Colors.white : MetroColors.textDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Return"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _getFare,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MetroColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Get Fare", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            if (_calculatedFare != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: MetroColors.lightOrangeBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: MetroColors.primaryOrange.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Text("Calculated Fare", style: TextStyle(fontSize: 14, color: MetroColors.textMuted)),
                    const SizedBox(height: 6),
                    Text(
                      "₹${_calculatedFare!.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: MetroColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Journey: $_fromStation → $_toStation ($_journeyType)",
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: MetroColors.textDark),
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
}
