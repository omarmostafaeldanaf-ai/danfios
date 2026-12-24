import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/dhikr_reminder_models.dart';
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
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    await init();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final ok = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return ok ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final ok = await android.requestNotificationsPermission();
      return ok ?? false;
    }
    return true;
  }

  Future<void> schedulePrayerNotifications({
    required List<PrayerTimeEntry> prayers,
    required Set<String> enabledPrayerIds,
    String? sheikhId,
  }) async {
    await init();
    for (var id = 100; id < 120; id++) {
      await _plugin.cancel(id);
    }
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
          NotificationDetails(
            android: const AndroidNotificationDetails(
              'aldanaf_adhan_v2',
              'تنبيهات الأذان',
              channelDescription: 'إشعارات مواقيت الصلاة والأذان',
              importance: Importance.max,
              priority: Priority.high,
              sound: RawResourceAndroidNotificationSound('adhan_mulla'),
              playSound: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
              sound: '${sheikhId ?? 'adhan_mulla'}.caf',
              interruptionLevel: InterruptionLevel.timeSensitive,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {}
    }
  }

  Future<bool> scheduleDelayedTestAdhan({
    required int seconds,
    required String sheikhName,
  }) async {
    await init();
    try {
      final tzTime = tz.TZDateTime.from(
        DateTime.now().add(Duration(seconds: seconds)),
        tz.local,
      );
      await _plugin.zonedSchedule(
        999,
        'تجربة الأذان — تطبيق الدنف',
        'نداء الصلاة بصوت $sheikhName',
        tzTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'aldanaf_adhan_test_v2',
            'تجربة الأذان',
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true,
            sound: RawResourceAndroidNotificationSound('adhan_mulla'),
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> scheduleDhikrReminders({
    required bool enabled,
    required int intervalMinutes,
    required List<DhikrReminderPhrase> phrases,
    required bool quietEnabled,
    required int quietStartHour,
    required int quietEndHour,
  }) async {
    await init();
    for (var id = 200; id < 224; id++) {
      await _plugin.cancel(id);
    }
    if (!enabled || phrases.isEmpty) return;

    final now = DateTime.now();
    var scheduledCount = 0;
    for (var step = 1; step <= 20; step++) {
      final target = now.add(Duration(minutes: intervalMinutes * step));
      if (quietEnabled && _isQuietHour(target.hour, quietStartHour, quietEndHour)) {
        continue;
      }
      final phrase = phrases[scheduledCount % phrases.length];
      try {
        await _plugin.zonedSchedule(
          200 + scheduledCount,
          phrase.shortTitleAr,
          phrase.textAr,
          tz.TZDateTime.from(target, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'aldanaf_dhikr',
              'تذكير الذكر',
              channelDescription: 'تنبيهات الأذكار الدورية',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
      scheduledCount++;
    }
  }

  bool _isQuietHour(int hour, int start, int end) {
    if (start == end) return false;
    if (start < end) return hour >= start && hour < end;
    return hour >= start || hour < end;
  }
}
