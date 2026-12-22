import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/prayer_models.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  Future<void> schedulePrayerNotifications({
    required List<PrayerTimeEntry> prayers,
    required Set<String> enabledPrayerIds,
  }) async {
    await init();
    await _plugin.cancelAll();
    final now = DateTime.now();
    var id = 100;
    for (final p in prayers) {
      if (!p.type.isAdhanPrayer || !enabledPrayerIds.contains(p.type.id)) {
        continue;
      }
      var scheduled = p.dateTime;
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime.from(scheduled, tz.local);
      try {
        await _plugin.zonedSchedule(
          id++,
          'حان الآن وقت صلاة ${p.type.nameAr}',
          'حيّ على الصلاة • تطبيق الدنف',
          tzTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'aldanaf_adhan',
              'تنبيهات الأذان',
              channelDescription: 'إشعارات مواقيت الصلاة والأذان',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        // Ignore scheduling errors on unsupported environments/simulators.
      }
    }
  }
}
