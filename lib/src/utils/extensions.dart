// String Extensions and Formatters

extension StringExtensions on String {
  // Capitalize first letter of each word
  String get capitalizeWords {
    return split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  // Capitalize first letter only
  String get capitalizeFirst {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  // Convert to title case
  String get toTitleCase => capitalizeWords;

  // Remove all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  // Remove extra whitespace (multiple spaces to single)
  String get normalizeWhitespace => replaceAll(RegExp(r'\s+'), ' ').trim();

  // Truncate with ellipsis
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  // Check if string is a valid email
  bool get isValidEmail {
    var emailRegExp = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
    );
    return emailRegExp.hasMatch(this);
  }

  // Check if string is a valid phone number
  bool get isValidPhone {
    var phoneRegExp = RegExp(r'^\+?[0-9\s\-\(\)]{10,15}$');
    var digitsOnly = replaceAll(RegExp(r'[^\d]'), '');
    return phoneRegExp.hasMatch(this) && digitsOnly.length >= 10;
  }

  // Format phone number for display
  String get formatPhone {
    var digits = replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 10) {
      return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
    } else if (digits.length == 11 && digits.startsWith('0')) {
      return '${digits.substring(0, 4)} ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    return this;
  }

  // Mask sensitive data (e.g., phone, email)
  String mask(
      {int visibleStart = 2, int visibleEnd = 2, String maskChar = '*'}) {
    if (length <= visibleStart + visibleEnd) return this;
    var start = substring(0, visibleStart);
    var end = substring(length - visibleEnd);
    var masked = maskChar * (length - visibleStart - visibleEnd);
    return '$start$masked$end';
  }

  // Generate initials from name
  String get initials {
    var words = trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return '';
    if (words.length == 1) return words[0].substring(0, 1).toUpperCase();
    return '${words[0].substring(0, 1)}${words.last.substring(0, 1)}'
        .toUpperCase();
  }

  // Convert to slug
  String get toSlug {
    return toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  // Parse to int safely
  int? toIntOrNull() => int.tryParse(this);

  // Parse to double safely
  double? toDoubleOrNull() => double.tryParse(this);

  // Check if numeric
  bool get isNumeric => RegExp(r'^[0-9]+$').hasMatch(this);

  // Check if alphanumeric
  bool get isAlphanumeric => RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);
}

// Number Extensions
extension NumberExtensions on num {
  // Format as currency
  String get asCurrency => toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      );

  // Format with commas
  String get withCommas => toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      );

  // Format as compact (1K, 1M, etc.)
  String get compact {
    if (this >= 1000000) {
      return '${(this / 1000000).toStringAsFixed(1)}M';
    } else if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}K';
    }
    return toString();
  }

  // Clamp between min and max
  num clampNum(num min, num max) =>
      this < min ? min : (this > max ? max : this);
}

// DateTime Extensions
extension DateTimeExtensions on DateTime {
  // Check if same day
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  // Check if same month
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  // Add business days
  DateTime addBusinessDays(int days) {
    var date = this;
    var added = 0;
    while (added < days) {
      date = date.add(const Duration(days: 1));
      if (date.weekday != DateTime.saturday &&
          date.weekday != DateTime.sunday) {
        added++;
      }
    }
    return date;
  }
}
