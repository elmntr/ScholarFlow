import 'package:intl/intl.dart';

class DateParser {
  DateParser._();

  /// Parses various date formats from text and returns a DateTime
  static DateTime? parseDate(String text) {
    final normalizedText = text.trim().toUpperCase();
    final now = DateTime.now();

    // Try parsing relative day references (Next MONDAY, This FRIDAY, etc.)
    final relativeDate = _parseRelativeDay(normalizedText, now);
    if (relativeDate != null) return relativeDate;

    // Try parsing month day format (FEB 3, FEBRUARY 3, etc.)
    final monthDayDate = _parseMonthDay(normalizedText, now);
    if (monthDayDate != null) return monthDayDate;

    // Try parsing full date formats (2026-01-25, 01/25/2026, etc.)
    final fullDate = _parseFullDate(normalizedText);
    if (fullDate != null) return fullDate;

    // Try parsing relative terms (TOMORROW, TODAY, etc.)
    final relativeTerm = _parseRelativeTerm(normalizedText, now);
    if (relativeTerm != null) return relativeTerm;

    return null;
  }

  /// Parse relative day names like "Next MONDAY", "This FRIDAY"
  static DateTime? _parseRelativeDay(String text, DateTime now) {
    final dayMap = {
      'MONDAY': DateTime.monday,
      'TUESDAY': DateTime.tuesday,
      'WEDNESDAY': DateTime.wednesday,
      'THURSDAY': DateTime.thursday,
      'FRIDAY': DateTime.friday,
      'SATURDAY': DateTime.saturday,
      'SUNDAY': DateTime.sunday,
    };

    for (final entry in dayMap.entries) {
      if (text.contains(entry.key)) {
        int daysToAdd;
        final targetDay = entry.value;
        final currentDay = now.weekday;

        if (text.contains('NEXT')) {
          // Next week's day
          daysToAdd = (targetDay - currentDay + 7) % 7;
          if (daysToAdd == 0) daysToAdd = 7;
        } else if (text.contains('THIS')) {
          // This week's day
          daysToAdd = targetDay - currentDay;
          if (daysToAdd < 0) daysToAdd += 7;
        } else {
          // Assume next occurrence
          daysToAdd = (targetDay - currentDay + 7) % 7;
          if (daysToAdd == 0) daysToAdd = 7;
        }

        return DateTime(now.year, now.month, now.day + daysToAdd, 23, 59);
      }
    }

    return null;
  }

  /// Parse month and day format (FEB 3, FEBRUARY 3, etc.)
  static DateTime? _parseMonthDay(String text, DateTime now) {
    final monthMap = {
      'JAN': 1,
      'JANUARY': 1,
      'FEB': 2,
      'FEBRUARY': 2,
      'MAR': 3,
      'MARCH': 3,
      'APR': 4,
      'APRIL': 4,
      'MAY': 5,
      'JUN': 6,
      'JUNE': 6,
      'JUL': 7,
      'JULY': 7,
      'AUG': 8,
      'AUGUST': 8,
      'SEP': 9,
      'SEPTEMBER': 9,
      'OCT': 10,
      'OCTOBER': 10,
      'NOV': 11,
      'NOVEMBER': 11,
      'DEC': 12,
      'DECEMBER': 12,
    };

    for (final entry in monthMap.entries) {
      final pattern = RegExp('${entry.key}\\s*(\\d{1,2})');
      final match = pattern.firstMatch(text);
      if (match != null) {
        final day = int.parse(match.group(1)!);
        var year = now.year;

        // If the date has passed this year, assume next year
        final tentativeDate = DateTime(year, entry.value, day);
        if (tentativeDate.isBefore(now)) {
          year++;
        }

        return DateTime(year, entry.value, day, 23, 59);
      }
    }

    return null;
  }

  /// Parse full date formats
  static DateTime? _parseFullDate(String text) {
    final formats = [
      'yyyy-MM-dd',
      'MM/dd/yyyy',
      'dd/MM/yyyy',
      'yyyy/MM/dd',
      'MM-dd-yyyy',
      'dd-MM-yyyy',
    ];

    for (final format in formats) {
      try {
        final date = DateFormat(format).parseStrict(text);
        return DateTime(date.year, date.month, date.day, 23, 59);
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  /// Parse relative terms (TODAY, TOMORROW, etc.)
  static DateTime? _parseRelativeTerm(String text, DateTime now) {
    if (text.contains('TODAY')) {
      return DateTime(now.year, now.month, now.day, 23, 59);
    }

    if (text.contains('TOMORROW')) {
      return DateTime(now.year, now.month, now.day + 1, 23, 59);
    }

    // Parse "IN X DAYS" pattern
    final inDaysPattern = RegExp(r'IN\s*(\d+)\s*DAYS?');
    final inDaysMatch = inDaysPattern.firstMatch(text);
    if (inDaysMatch != null) {
      final days = int.parse(inDaysMatch.group(1)!);
      return DateTime(now.year, now.month, now.day + days, 23, 59);
    }

    // Parse "X DAYS FROM NOW" pattern
    final daysFromNowPattern = RegExp(r'(\d+)\s*DAYS?\s*FROM\s*NOW');
    final daysFromNowMatch = daysFromNowPattern.firstMatch(text);
    if (daysFromNowMatch != null) {
      final days = int.parse(daysFromNowMatch.group(1)!);
      return DateTime(now.year, now.month, now.day + days, 23, 59);
    }

    // Parse "END OF WEEK" / "END OF MONTH"
    if (text.contains('END OF WEEK')) {
      final daysUntilSunday = DateTime.sunday - now.weekday;
      return DateTime(now.year, now.month, now.day + daysUntilSunday, 23, 59);
    }

    if (text.contains('END OF MONTH')) {
      return DateTime(now.year, now.month + 1, 0, 23, 59);
    }

    return null;
  }

  /// Format a DateTime to a readable string
  static String formatDate(DateTime date) {
    return DateFormat.yMMMd().format(date);
  }

  /// Format a DateTime with time
  static String formatDateTime(DateTime date) {
    return DateFormat.yMMMd().add_jm().format(date);
  }

  /// Get relative time string (e.g., "in 2 days", "tomorrow", "overdue")
  static String getRelativeTime(DateTime deadline) {
    final now = DateTime.now();
    final difference = deadline.difference(now);

    if (difference.isNegative) {
      final absDays = difference.inDays.abs();
      if (absDays == 0) return 'Overdue (today)';
      if (absDays == 1) return 'Overdue (1 day)';
      return 'Overdue ($absDays days)';
    }

    if (difference.inDays == 0) {
      if (difference.inHours == 0) return 'Due soon';
      return 'Due in ${difference.inHours} hours';
    }
    if (difference.inDays == 1) return 'Due tomorrow';
    if (difference.inDays < 7) return 'Due in ${difference.inDays} days';
    if (difference.inDays < 14) return 'Due next week';

    return formatDate(deadline);
  }
}
