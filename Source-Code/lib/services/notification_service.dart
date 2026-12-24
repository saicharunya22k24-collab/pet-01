import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> scheduleBoosterAlerts({
    required int baseId,
    required String petName,
    required String title,
    required DateTime dueDate,
  }) async {
    if (kIsWeb || !_initialized) return;
    const offsets = [30, 7, 1];
    for (int i = 0; i < offsets.length; i++) {
      final trigger = dueDate.subtract(Duration(days: offsets[i]));
      if (trigger.isBefore(DateTime.now())) continue;

      await _plugin.zonedSchedule(
        baseId + i,
        '$petName: $title due in ${offsets[i]} day(s)',
        'Tap to view certificate details or reschedule.',
        tz.TZDateTime.from(trigger, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'booster_reminders',
            'Booster Reminders',
            channelDescription: 'Pet vaccination and deworming reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
