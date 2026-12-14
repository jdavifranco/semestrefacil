import 'package:injectable/injectable.dart';

import '../../../domain/reminders/models/reminder.dart';
import '../../../domain/reminders/models/reminder_settings.dart';
import '../../../domain/reminders/repository/reminders_repository.dart';
import '../datasource/notifications_datasource.dart';
import '../datasource/reminder_settings_local_datasource.dart';

@Injectable(as: RemindersRepository)
class RemindersRepositoryImpl implements RemindersRepository {
  final ReminderSettingsLocalDataSource _settingsDataSource;
  final NotificationsDataSource _notificationsDataSource;

  RemindersRepositoryImpl(
    this._settingsDataSource,
    this._notificationsDataSource,
  );

  @override
  ReminderSettings getSettings() {
    const defaults = ReminderSettings();
    final status = _settingsDataSource.getStatus();
    final leadDays = {
      for (final days in _settingsDataSource.getLeadDays() ?? const <String>[])
        ?int.tryParse(days),
    };
    return ReminderSettings(
      status: ReminderStatus.values.firstWhere(
        (value) => value.name == status,
        orElse: () => defaults.status,
      ),
      leadDays: leadDays.isEmpty ? defaults.leadDays : leadDays,
      minuteOfDay: _settingsDataSource.getMinuteOfDay() ?? defaults.minuteOfDay,
    );
  }

  @override
  Future<void> saveSettings(ReminderSettings settings) {
    return _settingsDataSource.save(
      status: settings.status.name,
      leadDays: [for (final days in settings.leadDays) '$days'],
      minuteOfDay: settings.minuteOfDay,
    );
  }

  @override
  Future<bool> isAllowed() => _notificationsDataSource.areEnabled();

  @override
  Future<bool> requestPermission() =>
      _notificationsDataSource.requestPermission();

  @override
  Future<void> openPhoneSettings() => _notificationsDataSource.openSettings();

  @override
  Future<void> replaceAll(
    List<Reminder> reminders, {
    required ReminderMessage Function(Reminder reminder) describe,
  }) async {
    await _notificationsDataSource.cancelScheduled();
    for (final reminder in reminders) {
      final message = describe(reminder);
      await _notificationsDataSource.schedule((
        id: _idOf(reminder),
        title: message.title,
        body: message.body,
        time: reminder.time,
      ));
    }
  }

  /// The same for the same reminder in every plan, so a new one never replaces
  /// another activity's that is still on the screen.
  int _idOf(Reminder reminder) =>
      int.parse(reminder.activity.id) * 10 + reminder.leadDays;
}
