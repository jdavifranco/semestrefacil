/// Whether the student wants reminders. Nothing is sent while undecided: the
/// app asks first, and only then does Android ask for its permission.
enum ReminderStatus { undecided, on, off }

class ReminderSettings {
  /// The days before an activity the student can choose from.
  static const leadDayOptions = [7, 3, 1, 0];

  final ReminderStatus status;

  /// How many days before each activity to remind. Never empty.
  final Set<int> leadDays;

  /// The time of every reminder, in minutes since midnight.
  final int minuteOfDay;

  const ReminderSettings({
    this.status = ReminderStatus.undecided,
    this.leadDays = const {7, 1},
    this.minuteOfDay = 8 * 60,
  });

  bool get isOn => status == ReminderStatus.on;

  ReminderSettings copyWith({
    ReminderStatus? status,
    Set<int>? leadDays,
    int? minuteOfDay,
  }) {
    return ReminderSettings(
      status: status ?? this.status,
      leadDays: leadDays ?? this.leadDays,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    );
  }
}
