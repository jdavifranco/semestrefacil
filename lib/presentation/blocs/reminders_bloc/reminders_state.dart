import '../../../domain/reminders/models/reminder.dart';
import '../../../domain/reminders/models/reminder_settings.dart';

class RemindersState {
  final ReminderSettings settings;

  /// Whether the phone lets the app show notifications.
  final bool isAllowed;

  /// The last attempt to schedule failed: what is scheduled may be outdated.
  final bool hasError;

  /// What is scheduled, the closest first.
  final List<Reminder> scheduled;

  const RemindersState({
    required this.settings,
    this.isAllowed = true,
    this.hasError = false,
    this.scheduled = const [],
  });

  bool get isUndecided => settings.status == ReminderStatus.undecided;

  /// Turned on in the app, but off in the phone's settings.
  bool get isBlocked => settings.isOn && !isAllowed;

  RemindersState copyWith({
    ReminderSettings? settings,
    bool? isAllowed,
    bool? hasError,
    List<Reminder>? scheduled,
  }) {
    return RemindersState(
      settings: settings ?? this.settings,
      isAllowed: isAllowed ?? this.isAllowed,
      hasError: hasError ?? this.hasError,
      scheduled: scheduled ?? this.scheduled,
    );
  }
}
