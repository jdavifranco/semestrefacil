import 'package:injectable/injectable.dart';

import '../models/reminder_settings.dart';
import '../repository/reminders_repository.dart';

@injectable
class SaveReminderSettings {
  final RemindersRepository _remindersRepository;

  SaveReminderSettings(this._remindersRepository);

  Future<void> call(ReminderSettings settings) {
    return _remindersRepository.saveSettings(settings);
  }
}
