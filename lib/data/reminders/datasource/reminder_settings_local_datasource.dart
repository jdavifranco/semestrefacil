import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@injectable
class ReminderSettingsLocalDataSource {
  static const _statusKey = 'reminders_status';
  static const _leadDaysKey = 'reminders_lead_days';
  static const _minuteOfDayKey = 'reminders_minute_of_day';

  final SharedPreferences _prefs;

  ReminderSettingsLocalDataSource(this._prefs);

  String? getStatus() => _prefs.getString(_statusKey);

  List<String>? getLeadDays() => _prefs.getStringList(_leadDaysKey);

  int? getMinuteOfDay() => _prefs.getInt(_minuteOfDayKey);

  Future<void> save({
    required String status,
    required List<String> leadDays,
    required int minuteOfDay,
  }) async {
    await _prefs.setString(_statusKey, status);
    await _prefs.setStringList(_leadDaysKey, leadDays);
    await _prefs.setInt(_minuteOfDayKey, minuteOfDay);
  }
}
