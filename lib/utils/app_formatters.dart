import 'package:intl/intl.dart';

class AppFormatters {
  static final DateFormat _dateFormat = DateFormat('yyyy.MM.dd', 'ko_KR');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'ko_KR');
  static final DateFormat _clockTimeFormat = DateFormat('HH:mm:ss', 'ko_KR');
  static final DateFormat _shortDateFormat = DateFormat('M/d', 'ko_KR');
  static final DateFormat _monthDayDotFormat = DateFormat('MM.dd', 'ko_KR');
  static final DateFormat _dateTimeFormat = DateFormat(
    'yyyy.MM.dd HH:mm',
    'ko_KR',
  );
  static final DateFormat _figmaDateFormat = DateFormat(
    'yyyy.MM.dd EEE',
    'en_US',
  );

  static String formatDate(DateTime dateTime) => _dateFormat.format(dateTime);

  static String formatShortDate(DateTime dateTime) =>
      _shortDateFormat.format(dateTime);

  static String formatMonthDayDot(DateTime dateTime) =>
      _monthDayDotFormat.format(dateTime);

  static String formatTime(DateTime dateTime) => _timeFormat.format(dateTime);

  static String formatClockTime(DateTime? dateTime) {
    if (dateTime == null) {
      return '--:--:--';
    }

    return _clockTimeFormat.format(dateTime);
  }

  static String formatDateTime(DateTime dateTime) =>
      _dateTimeFormat.format(dateTime);

  static String formatFigmaDate(DateTime dateTime) =>
      _figmaDateFormat.format(dateTime).toUpperCase();

  static String formatRelativeMealTime(
    DateTime? dateTime, {
    String emptyText = '--',
  }) {
    if (dateTime == null) {
      return emptyText;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);

    final prefix = switch (target.compareTo(today)) {
      0 => '오늘',
      _ when target == tomorrow => '내일',
      _ => formatDate(dateTime),
    };

    final meridiem = dateTime.hour < 12 ? '오전' : '오후';
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$prefix $meridiem ${hour.toString().padLeft(2, '0')}:$minute';
  }

  static String formatDuration(Duration duration) {
    final totalMinutes = duration.inMinutes < 0 ? 0 : duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '$hours시간 ${minutes.toString().padLeft(2, '0')}분';
  }

  static String formatDigitalDuration(Duration duration) {
    final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  static String formatWeight(double weight) {
    return weight == weight.roundToDouble()
        ? weight.toStringAsFixed(0)
        : weight.toStringAsFixed(1);
  }

  static String formatLastMeal(DateTime? lastMealTime) {
    if (lastMealTime == null) {
      return '기록 없음';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(
      lastMealTime.year,
      lastMealTime.month,
      lastMealTime.day,
    );

    if (target == today) {
      return '오늘 ${formatTime(lastMealTime)}';
    }

    if (target == yesterday) {
      return '어제 ${formatTime(lastMealTime)}';
    }

    return '${formatShortDate(lastMealTime)} ${formatTime(lastMealTime)}';
  }

  static String formatHistoryDayLabel(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (target == today) {
      return '오늘';
    }

    if (target == yesterday) {
      return '어제';
    }

    return formatShortDate(dateTime);
  }
}
