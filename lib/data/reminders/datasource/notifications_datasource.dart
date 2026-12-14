import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/timezone.dart' as tz;

typedef ScheduledNotification = ({
  int id,
  String title,
  String body,
  DateTime time,
});

/// The phone's notifications. Only Android is set up.
@lazySingleton
class NotificationsDataSource {
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      // Shown in the phone's settings, next to the app's name.
      'Lembretes',
      channelDescription: 'Avisos antes das provas e das entregas.',
      // Pops up on the screen instead of only adding an icon to the status
      // bar.
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;

  NotificationsDataSource(this._plugin);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> areEnabled() async {
    await _initialize();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Before Android 13 there is nothing to ask, and this only says whether
  /// they are on.
  Future<bool> requestPermission() async {
    await _initialize();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  Future<void> openSettings() async {
    await _initialize();
    await _plugin.openAppNotificationSettings();
  }

  /// The ones already shown stay until the student dismisses them.
  Future<void> cancelScheduled() async {
    await _initialize();
    await _plugin.cancelAllPendingNotifications();
  }

  Future<void> schedule(ScheduledNotification notification) async {
    await _initialize();
    await _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      // An instant, so UTC will do. It saves bundling the time zones.
      scheduledDate: tz.TZDateTime.from(notification.time, tz.UTC),
      notificationDetails: _details,
      // Android may deliver it up to an hour late. Being exact takes a
      // permission meant for alarm clocks.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> _initialize() => _initialization ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
  );
}
