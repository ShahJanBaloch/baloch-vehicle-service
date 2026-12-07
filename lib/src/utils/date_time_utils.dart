// Date and Time Formatting Utilities

import 'package:intl/intl.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';

class DateTimeUtils {
  // Formatters
  static final DateFormat _dateFormat = DateFormat(AppConstants.dateFormat);
  static final DateFormat _timeFormat = DateFormat(AppConstants.timeFormat);
  static final DateFormat _dateTimeFormat =
      DateFormat(AppConstants.dateTimeFormat);
  static final DateFormat _serverDateFormat =
      DateFormat(AppConstants.serverDateFormat);
  static final DateFormat _serverTimeFormat =
      DateFormat(AppConstants.serverTimeFormat);
  static final DateFormat _serverDateTimeFormat =
      DateFormat(AppConstants.serverDateTimeFormat);
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM');
  static final DateFormat _fullDateFormat = DateFormat('EEEE, dd MMMM yyyy');

  // Format date for display (dd/MM/yyyy)
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  // Format time for display (HH:mm)
  static String formatTime(DateTime time) {
    return _timeFormat.format(time);
  }

  // Format date and time for display
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  // Format for server (yyyy-MM-dd)
  static String formatServerDate(DateTime date) {
    return _serverDateFormat.format(date);
  }

  // Format time for server (HH:mm:ss)
  static String formatServerTime(DateTime time) {
    return _serverTimeFormat.format(time);
  }

  // Format dateTime for server (ISO 8601)
  static String formatServerDateTime(DateTime dateTime) {
    return _serverDateTimeFormat.format(dateTime);
  }

  // Format month and year
  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  // Format day and month
  static String formatDayMonth(DateTime date) {
    return _dayMonthFormat.format(date);
  }

  // Format full date
  static String formatFullDate(DateTime date) {
    return _fullDateFormat.format(date);
  }

  // Parse date string (dd/MM/yyyy)
  static DateTime? parseDate(String dateString) {
    try {
      return _dateFormat.parseStrict(dateString);
    } catch (e) {
      return null;
    }
  }

  // Parse time string (HH:mm)
  static DateTime? parseTime(String timeString) {
    try {
      return _timeFormat.parseStrict(timeString);
    } catch (e) {
      return null;
    }
  }

  // Parse dateTime string (dd/MM/yyyy HH:mm)
  static DateTime? parseDateTime(String dateTimeString) {
    try {
      return _dateTimeFormat.parseStrict(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  // Parse server date string (yyyy-MM-dd)
  static DateTime? parseServerDate(String dateString) {
    try {
      return _serverDateFormat.parseStrict(dateString);
    } catch (e) {
      return null;
    }
  }

  // Parse server dateTime string (ISO 8601)
  static DateTime? parseServerDateTime(String dateTimeString) {
    try {
      return _serverDateTimeFormat.parseStrict(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  // Combine date and time
  static DateTime combineDateTime(DateTime date, DateTime time) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  // Check if date is today
  static bool isToday(DateTime date) {
    var now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Check if date is in the past
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  // Check if date is in the future
  static bool isFuture(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  // Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  // Get relative time string (e.g., "2 hours ago", "in 3 days")
  static String getRelativeTime(DateTime dateTime) {
    var now = DateTime.now();
    var difference = dateTime.difference(now);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) return 'Tomorrow';
      if (difference.inDays < 7) return 'In ${difference.inDays} days';
      return formatDate(dateTime);
    } else if (difference.inDays < 0) {
      var daysAgo = difference.inDays.abs();
      if (daysAgo == 1) return 'Yesterday';
      if (daysAgo < 7) return '$daysAgo days ago';
      return formatDate(dateTime);
    } else if (difference.inHours > 0) {
      return 'In ${difference.inHours} hour${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'In ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'Just now';
    }
  }

  // Get time ago string
  static String getTimeAgo(DateTime dateTime) {
    var now = DateTime.now();
    var difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) return 'Yesterday';
      if (difference.inDays < 7) return '${difference.inDays} days ago';
      if (difference.inDays < 30) {
        return '${(difference.inDays / 7).floor()} weeks ago';
      }
      if (difference.inDays < 365) {
        return '${(difference.inDays / 30).floor()} months ago';
      }
      return '${(difference.inDays / 365).floor()} years ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  // Generate time slots for booking (e.g., 9:00 AM - 6:00 PM, 30 min intervals)
  static List<DateTime> generateTimeSlots({
    required DateTime date,
    int startHour = 9,
    int endHour = 18,
    int intervalMinutes = 30,
  }) {
    var slots = <DateTime>[];
    var current = DateTime(date.year, date.month, date.day, startHour);
    var end = DateTime(date.year, date.month, date.day, endHour);

    while (current.isBefore(end)) {
      slots.add(current);
      current = current.add(Duration(minutes: intervalMinutes));
    }

    return slots;
  }
}
