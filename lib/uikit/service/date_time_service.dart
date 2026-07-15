
class DateTimeService {
  static bool isValidTime(String text) {
    final t = text.trim();
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(t);
    if (m == null) return false;
    final h = int.tryParse(m.group(1)!);
    final mm = int.tryParse(m.group(2)!);
    if (h == null || mm == null) return false;
    return h >= 0 && h <= 23 && mm >= 0 && mm <= 59;
  }

  static DateTime? parseTimeOnDate(DateTime base, String text) {
    final t = text.trim();
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(t);
    if (m == null) return null;
    final h = int.tryParse(m.group(1)!);
    final mm = int.tryParse(m.group(2)!);
    if (h == null || mm == null) return null;
    if (h < 0 || h > 23 || mm < 0 || mm > 59) return null;
    return DateTime(base.year, base.month, base.day, h, mm);
  }

  static double calculateHours(String startTime, String endTime) {
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');

    if (startParts.length != 2 || endParts.length != 2) {
      return 0;
    }

    try {
      final startHour = int.parse(startParts[0]);
      final startMin = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMin = int.parse(endParts[1]);

      final startTotal = startHour * 60 + startMin;
      final endTotal = endHour * 60 + endMin;

      var diff = endTotal - startTotal;
      if (diff < 0) {
        diff += 24 * 60;
      }
      return diff / 60;
    } catch (e) {
      return 0;
    }
  }
}
