import 'package:flutter/foundation.dart';

/// A time of the day, without a date.
///
/// ```dart
/// const CTime(9)
/// const CTime(18, 30)
/// CTime.now().on(DateTime(2027, 1, 31)) // a DateTime
/// ```
@immutable
class CTime implements Comparable<CTime> {
  /// Creates a time from an [hour] of 0 to 23 and a [minute].
  const new(this.hour, [this.minute = 0])
    : assert(hour >= 0 && hour < 24, 'Use an hour from 0 to 23.'),
      assert(minute >= 0 && minute < 60, 'Use a minute from 0 to 59.');

  /// The time of [date].
  new of(DateTime date) : this(date.hour, date.minute);

  /// The current time.
  new now() : this.of(DateTime.now());

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// Minutes since midnight.
  int get minutes => hour * 60 + minute;

  /// This time on a [day].
  DateTime on(DateTime day) => day.isUtc
      ? DateTime.utc(day.year, day.month, day.day, hour, minute)
      : DateTime(day.year, day.month, day.day, hour, minute);

  @override
  int compareTo(CTime other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) => other is CTime && other.minutes == minutes;

  @override
  int get hashCode => minutes;

  @override
  String toString() =>
      '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';
}
