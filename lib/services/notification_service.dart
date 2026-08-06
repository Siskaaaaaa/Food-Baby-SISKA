import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

static Future<void> requestPermission() async {
  final androidImplementation =
      flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
  await androidImplementation?.requestNotificationsPermission();
}

static Future<void> testNotification() async {
  await flutterLocalNotificationsPlugin.show(
    999,
    "TEST",
    "Notifikasi berhasil",
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'jadwal_channel',
        'Jadwal MPASI',
        channelDescription: 'Pengingat jadwal MPASI',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
  );
}

static Future initialize() async {
  const AndroidInitializationSettings android =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings settings =
      InitializationSettings(android: android);

  await flutterLocalNotificationsPlugin.initialize(settings);

  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

  await requestPermission();
}

static Future scheduleNotification({
  required int id,
  required String title,
  required String body,
  required DateTime dateTime,
}) async {

  print("Sekarang : ${DateTime.now()}");
  print("Jadwal   : $dateTime");

  final tzDate = tz.TZDateTime.from(dateTime, tz.local);

  print("TZ Jadwal: $tzDate");

  await flutterLocalNotificationsPlugin.zonedSchedule(
    id,
    title,
    body,
    tzDate,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'jadwal_channel',
        'Jadwal MPASI',
        channelDescription: 'Pengingat jadwal MPASI',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );

  print("Schedule berhasil");
}
  static Future cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }
}