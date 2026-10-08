import 'package:flutter/material.dart';
import 'app_state.dart';
import 'colors.dart';

class StationListView extends StatefulWidget {
  const StationListView({super.key});

  @override
  State<StationListView> createState() => _StationListViewState();
}

class _StationListViewState extends State<StationListView> {
  String _activeLine = "EW"; // "EW" or "NS"

  @override
  Widget build(BuildContext context) {
    final stations = _activeLine == "EW" ? ewLineStations : nsLineStations;
    final lineColor = _activeLine == "EW" ? MetroColors.ewBlue : MetroColors.nsRed;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Station List"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Line Toggle Pill
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _activeLine = "EW"),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: _activeLine == "EW" ? MetroColors.ewBlue : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "EW Line",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _activeLine == "EW" ? Colors.white : MetroColors.textDark,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _activeLine = "NS"),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: _activeLine == "NS" ? MetroColors.nsRed : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "NS Line",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _activeLine == "NS" ? Colors.white : MetroColors.textDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Metro Vertical Line & Station List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              itemCount: stations.length,
              itemBuilder: (context, index) {
                final station = stations[index];
                final isFirst = index == 0;
                final isLast = index == stations.length - 1;

                return IntrinsicHeight(
                  child: Row(
                    children: [
                      // Station Name
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            station.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: MetroColors.textDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Vertical Line and Circle Node
                      SizedBox(
                        width: 24,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Vertical Line
                            Positioned(
                              top: isFirst ? 16 : 0,
                              bottom: isLast ? 16 : 0,
                              child: Container(
                                width: 5,
                                color: lineColor,
                              ),
                            ),
                            // Node Dot
                            Container(
                              width: isFirst ? 18 : 12,
                              height: isFirst ? 18 : 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(color: lineColor, width: isFirst ? 4 : 3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
