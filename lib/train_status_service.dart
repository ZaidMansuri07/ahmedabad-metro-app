import 'api_service.dart';

// ============================================================================
// TRAIN STATUS SERVICE
// Uses the timetable from the Google Sheet (first train, last train and
// peak / off-peak frequency) to work out, for the current moment:
//   - when the next train is due,
//   - whether the last train is close (warning),
//   - whether it is peak hour (crowd level).
// ============================================================================

enum CrowdLevel { low, moderate, high }

class TrainStatus {
  final String line; // "EW" or "NS"
  final bool running;
  final int? minutesToNextTrain;
  final int frequencyMinutes;
  final String firstTrain;
  final String lastTrain;
  final int? minutesToLastTrain;
  final CrowdLevel crowd;
  final String message;

  const TrainStatus({
    required this.line,
    required this.running,
    required this.minutesToNextTrain,
    required this.frequencyMinutes,
    required this.firstTrain,
    required this.lastTrain,
    required this.minutesToLastTrain,
    required this.crowd,
    required this.message,
  });

  /// True when the last train of the day leaves within the next hour.
  bool get lastTrainSoon => minutesToLastTrain != null && minutesToLastTrain! <= 60;

  String get lineName => line == "EW" ? "East-West Line" : "North-South Line";
}

class TrainStatusService {
  static List<Map<String, String>>? _cache;

  /// Default timetable, used when the sheet cannot be reached.
  static const List<Map<String, String>> _fallback = [
    {'line': 'East-West Line (EW)', 'dayType': 'Weekdays (Mon-Fri)', 'firstTrain': '06:20 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 10 Mins', 'offPeakFrequency': 'Every 15 Mins'},
    {'line': 'East-West Line (EW)', 'dayType': 'Saturdays', 'firstTrain': '06:20 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 12 Mins', 'offPeakFrequency': 'Every 15 Mins'},
    {'line': 'East-West Line (EW)', 'dayType': 'Sundays / Holidays', 'firstTrain': '07:00 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 15 Mins', 'offPeakFrequency': 'Every 20 Mins'},
    {'line': 'North-South Line (NS)', 'dayType': 'Weekdays (Mon-Fri)', 'firstTrain': '06:20 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 10 Mins', 'offPeakFrequency': 'Every 15 Mins'},
    {'line': 'North-South Line (NS)', 'dayType': 'Saturdays', 'firstTrain': '06:20 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 12 Mins', 'offPeakFrequency': 'Every 15 Mins'},
    {'line': 'North-South Line (NS)', 'dayType': 'Sundays / Holidays', 'firstTrain': '07:00 AM', 'lastTrain': '10:00 PM', 'peakFrequency': 'Every 15 Mins', 'offPeakFrequency': 'Every 20 Mins'},
  ];

  /// Loads the timetable once from the sheet and keeps it in memory.
  static Future<List<Map<String, String>>> loadTimetable({bool refresh = false}) async {
    if (_cache != null && !refresh) return _cache!;
    final list = await ApiService.fetchTimetableFromSheet();
    _cache = list.isEmpty ? _fallback : list;
    return _cache!;
  }

  /// Peak hours: 8–11 AM and 5–8 PM on weekdays.
  static bool isPeak(DateTime now) {
    if (now.weekday > 5) return false;
    final h = now.hour;
    return (h >= 8 && h < 11) || (h >= 17 && h < 20);
  }

  static CrowdLevel crowdLevel(DateTime now) {
    if (isPeak(now)) return CrowdLevel.high;
    final h = now.hour;
    if (now.weekday <= 5 && ((h >= 11 && h < 13) || (h >= 16 && h < 17) || (h >= 20 && h < 21))) {
      return CrowdLevel.moderate;
    }
    return CrowdLevel.low;
  }

  /// Parses "06:20 AM", "22:00" or a Google Sheets time like "1899-12-30T14:20:00.000Z"
  /// into minutes after midnight.
  static int? parseMinutes(String raw) {
    final s = raw.trim().toUpperCase();
    if (s.isEmpty) return null;
    if (s.contains('T') && s.contains('Z')) {
      final dt = DateTime.tryParse(s);
      return dt == null ? null : dt.hour * 60 + dt.minute;
    }
    final m = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)?').firstMatch(s);
    if (m == null) return null;
    var hour = int.parse(m.group(1)!);
    final minute = int.parse(m.group(2)!);
    final period = m.group(3);
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  static int _parseFrequency(String raw, int fallback) {
    final m = RegExp(r'(\d+)').firstMatch(raw);
    return m == null ? fallback : int.parse(m.group(1)!);
  }

  static String formatClock(int minutesOfDay) {
    final h24 = (minutesOfDay ~/ 60) % 24;
    final m = minutesOfDay % 60;
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return "${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} ${h24 >= 12 ? 'PM' : 'AM'}";
  }

  static Map<String, String>? _rowFor(List<Map<String, String>> timetable, String line, DateTime now) {
    final dayKey = now.weekday <= 5 ? 'week' : (now.weekday == 6 ? 'sat' : 'sun');
    bool lineMatches(Map<String, String> r) {
      final l = (r['line'] ?? '').toUpperCase();
      return line == "EW" ? (l.contains('EW') || l.contains('EAST')) : (l.contains('NS') || l.contains('NORTH'));
    }

    for (final r in timetable) {
      if (lineMatches(r) && (r['dayType'] ?? '').toLowerCase().contains(dayKey)) return r;
    }
    for (final r in timetable) {
      if (lineMatches(r)) return r;
    }
    return null;
  }

  /// Works out the live status of one line at time [now].
  static TrainStatus statusFor(List<Map<String, String>> timetable, String line, DateTime now) {
    final row = _rowFor(timetable, line, now) ?? _rowFor(_fallback, line, now)!;
    final first = parseMinutes(row['firstTrain'] ?? '') ?? parseMinutes('06:20 AM')!;
    final last = parseMinutes(row['lastTrain'] ?? '') ?? parseMinutes('10:00 PM')!;
    final peak = isPeak(now);
    final freq = peak
        ? _parseFrequency(row['peakFrequency'] ?? '', 10)
        : _parseFrequency(row['offPeakFrequency'] ?? '', 15);
    final nowMin = now.hour * 60 + now.minute;
    final crowd = crowdLevel(now);

    if (nowMin < first) {
      return TrainStatus(
        line: line, running: false, minutesToNextTrain: first - nowMin, frequencyMinutes: freq,
        firstTrain: formatClock(first), lastTrain: formatClock(last), minutesToLastTrain: null,
        crowd: crowd, message: "Service starts at ${formatClock(first)}",
      );
    }
    if (nowMin > last) {
      return TrainStatus(
        line: line, running: false, minutesToNextTrain: null, frequencyMinutes: freq,
        firstTrain: formatClock(first), lastTrain: formatClock(last), minutesToLastTrain: null,
        crowd: CrowdLevel.low, message: "Service closed. First train tomorrow at ${formatClock(first)}",
      );
    }

    // Trains leave every [freq] minutes starting from the first train.
    final sinceFirst = nowMin - first;
    var next = (freq - sinceFirst % freq) % freq;
    if (nowMin + next > last) next = last - nowMin;
    final toLast = last - nowMin;
    final msg = toLast <= 60
        ? "Last train at ${formatClock(last)} — only $toLast min left!"
        : (next == 0 ? "Train arriving now" : "Next train in $next min");

    return TrainStatus(
      line: line, running: true, minutesToNextTrain: next, frequencyMinutes: freq,
      firstTrain: formatClock(first), lastTrain: formatClock(last), minutesToLastTrain: toLast,
      crowd: crowd, message: msg,
    );
  }
}
