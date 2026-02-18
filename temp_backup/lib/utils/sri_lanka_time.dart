// lib/utils/sri_lanka_time.dart
import 'dart:async';

class SriLankaTime {
  static DateTime get now {
    final utcNow = DateTime.now().toUtc();
    // Sri Lanka is GMT+5:30
    return utcNow.add(const Duration(hours: 5, minutes: 30));
  }

  static String get formattedTime {
    final time = now;
    return '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';
  }

  static String get formattedDate {
    final time = now;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${time.day} ${months[time.month - 1]} ${time.year}';
  }

  static String get formattedDateTime {
    return '$formattedTime • $formattedDate';
  }

  static String get amPmTime {
    final time = now;
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${_twoDigits(displayHour)}:${_twoDigits(minute)} $period';
  }

  static String get fullDate {
    final time = now;
    final weekdays = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday', 
      'Thursday', 'Friday', 'Saturday'
    ];
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${weekdays[time.weekday - 1]}, ${time.day} ${months[time.month - 1]} ${time.year}';
  }

  static String _twoDigits(int n) => n.toString().padLeft(2, '0');
}