import 'package:flutter/material.dart';
import 'api_service.dart';
import 'colors.dart';

class TimeTableView extends StatefulWidget {
  const TimeTableView({super.key});

  @override
  State<TimeTableView> createState() => _TimeTableViewState();
}

class _TimeTableViewState extends State<TimeTableView> {
  List<Map<String, String>> _timetable = [];
  bool _isLoading = true;
  String _selectedDayType = "All Days";

  @override
  void initState() {
    super.initState();
    _loadTimetableFromSheet();
  }

  void _loadTimetableFromSheet() async {
    setState(() => _isLoading = true);
    final list = await ApiService.fetchTimetableFromSheet();
    if (mounted) {
      setState(() {
        _timetable = list;
        _isLoading = false;
      });
    }
  }

  String _cleanTime(String? raw, String defaultTime) {
    if (raw == null || raw.isEmpty) return defaultTime;
    final str = raw.trim();

    // Clean Google Sheets ISO date string conversion (e.g. 1899-12-30T14:20:00.000Z)
    if (str.contains('T') && str.contains('Z')) {
      try {
        final dt = DateTime.parse(str);
        final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
        final minute = dt.minute.toString().padLeft(2, '0');
        final period = dt.hour >= 12 ? 'PM' : 'AM';
        return '${hour.toString().padLeft(2, '0')}:$minute $period';
      } catch (_) {}
    }

    if (str.length > 15) {
      return str.split('T')[0];
    }

    return str;
  }

  List<Map<String, String>> _getFilteredList() {
    if (_timetable.isEmpty) {
      return [
        {
          'line': 'East-West Line (EW)',
          'dayType': 'Weekdays (Mon-Fri)',
          'firstTrain': '06:20 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 10 Mins',
          'offPeakFrequency': 'Every 15 Mins',
        },
        {
          'line': 'East-West Line (EW)',
          'dayType': 'Saturdays',
          'firstTrain': '06:20 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 12 Mins',
          'offPeakFrequency': 'Every 15 Mins',
        },
        {
          'line': 'East-West Line (EW)',
          'dayType': 'Sundays / Holidays',
          'firstTrain': '07:00 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 15 Mins',
          'offPeakFrequency': 'Every 20 Mins',
        },
        {
          'line': 'North-South Line (NS)',
          'dayType': 'Weekdays (Mon-Fri)',
          'firstTrain': '06:20 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 10 Mins',
          'offPeakFrequency': 'Every 15 Mins',
        },
        {
          'line': 'North-South Line (NS)',
          'dayType': 'Saturdays',
          'firstTrain': '06:20 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 12 Mins',
          'offPeakFrequency': 'Every 15 Mins',
        },
        {
          'line': 'North-South Line (NS)',
          'dayType': 'Sundays / Holidays',
          'firstTrain': '07:00 AM',
          'lastTrain': '10:00 PM',
          'peakFrequency': 'Every 15 Mins',
          'offPeakFrequency': 'Every 20 Mins',
        },
      ];
    }

    if (_selectedDayType == "All Days") return _timetable;

    return _timetable.where((item) {
      final day = item['dayType']?.toLowerCase() ?? '';
      return day.contains(_selectedDayType.toLowerCase().split(' ')[0]);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayList = _getFilteredList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Time Table"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTimetableFromSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Day Type Filter Pill Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["All Days", "Weekdays", "Saturdays", "Sundays"]
                    .map((day) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(day),
                            selected: _selectedDayType == day,
                            selectedColor: MetroColors.primaryOrange,
                            labelStyle: TextStyle(
                              color: _selectedDayType == day ? Colors.white : MetroColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedDayType = day);
                            },
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),

          // Timetable List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: MetroColors.primaryOrange),
                        SizedBox(height: 12),
                        Text("Fetching timetable from Metro Server..."),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: displayList.length,
                    itemBuilder: (context, index) {
                      final item = displayList[index];
                      final isEw = (item['line'] ?? '').contains('EW') || (item['line'] ?? '').contains('East');
                      final lineColor = isEw ? MetroColors.ewBlue : MetroColors.nsRed;

                      final firstTrainText = _cleanTime(item['firstTrain'], '06:20 AM');
                      final lastTrainText = _cleanTime(item['lastTrain'], '10:00 PM');

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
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
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(width: 5, height: 22, color: lineColor),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item['line'] ?? 'Metro Line',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: lineColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['dayType'] ?? 'Day',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: lineColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),

                            // First / Last Train Times with Overflow Protection
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("First Train", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                                      const SizedBox(height: 4),
                                      Text(
                                        firstTrainText,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text("Last Train", style: TextStyle(fontSize: 12, color: MetroColors.textMuted)),
                                      const SizedBox(height: 4),
                                      Text(
                                        lastTrainText,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Responsive Row for Frequencies
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(Icons.flash_on, size: 16, color: MetroColors.primaryOrange),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          "Peak: ${item['peakFrequency'] ?? 'Every 10 Mins'}",
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(Icons.schedule, size: 16, color: MetroColors.ewBlue),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          "Off-Peak: ${item['offPeakFrequency'] ?? 'Every 15 Mins'}",
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
