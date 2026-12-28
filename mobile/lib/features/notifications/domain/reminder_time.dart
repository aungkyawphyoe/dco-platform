/// A local wall-clock time, independent of the date and UTC offset.
class ReminderTime {
  const ReminderTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  static const standard = ReminderTime(9, 0);

  final int hour;
  final int minute;

  DateTime on(DateTime date, {int dayOffset = 0}) =>
      DateTime(date.year, date.month, date.day + dayOffset, hour, minute);
}
