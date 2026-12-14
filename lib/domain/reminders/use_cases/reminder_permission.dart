import 'package:injectable/injectable.dart';

import '../repository/reminders_repository.dart';

/// The phone's permission to show notifications.
@injectable
class ReminderPermission {
  final RemindersRepository _remindersRepository;

  ReminderPermission(this._remindersRepository);

  Future<bool> isGranted() => _remindersRepository.isAllowed();

  /// Returns whether it is granted in the end.
  Future<bool> request() => _remindersRepository.requestPermission();

  Future<void> openPhoneSettings() => _remindersRepository.openPhoneSettings();
}
