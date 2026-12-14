import 'package:injectable/injectable.dart';

import '../models/reminder_settings.dart';
import '../repository/reminders_repository.dart';

@injectable
class GetReminderSettings {
  final RemindersRepository _remindersRepository;

  GetReminderSettings(this._remindersRepository);

  ReminderSettings call() {
    return _remindersRepository.getSettings();
  }
}
