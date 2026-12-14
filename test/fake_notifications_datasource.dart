import 'package:semestrefacil/data/reminders/datasource/notifications_datasource.dart';

/// The phone's notifications, in memory.
class FakeNotificationsDataSource implements NotificationsDataSource {
  bool enabled;
  var scheduled = <ScheduledNotification>[];

  FakeNotificationsDataSource({this.enabled = true});

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async => enabled;

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> cancelScheduled() async => scheduled = [];

  @override
  Future<void> schedule(ScheduledNotification notification) async =>
      scheduled.add(notification);
}
