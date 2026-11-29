import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// خدمة الإشعارات والتنبيهات المجدولة الدقيقة للأذان بنظام منبه أندرويد (Alarm System)
/// تعمل وتوقظ الموبايل وتصدر الصوت حتى لو كان التطبيق مغلقاً تماماً أو الجهاز في وضع النوم العميق.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      final String name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const init = InitializationSettings(android: android);
    await plugin.initialize(init);

    final androidPlugin = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    // إنشاء قناة منبهات الصلاة عالية الأهمية برنين المنبه المباشر
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'adhan_alarm_channel_v3',
      'تنبيهات الصلاة والأذان (نظام المنبه)',
      description: 'إشعارات بصوت منبه الصلاة تعمل حتى عند إغلاق التطبيق',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await androidPlugin?.createNotificationChannel(channel);

    _initialized = true;
  }

  Future<void> cancelPrayerNotifications() async {
    for (int id = 1001; id <= 1010; id++) {
      await plugin.cancel(id);
    }
  }

  /// جدولة أذان صلاة دقيق يوقظ الشاشة ويصُدر الصوت عند إغلاق التطبيق
  Future<void> schedulePrayer({
    required int id,
    required String title,
    required String body,
    required DateTime whenLocal,
  }) async {
    if (whenLocal.isBefore(DateTime.now())) return;
    final scheduled = tz.TZDateTime.from(whenLocal, tz.local);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'adhan_alarm_channel_v3',
        'تنبيهات الصلاة والأذان (نظام المنبه)',
        channelDescription: 'إشعارات بصوت منبه الصلاة تعمل حتى عند إغلاق التطبيق',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true, // إيقاظ الشاشة وعرض التنبيه على شاشة القفل عند النوم
        category: AndroidNotificationCategory.alarm, // المعاملة كمنبه نظامي
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
      ),
    );

    await plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // العمل في وضع النوم العميق Doze Mode
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );
  }
}
