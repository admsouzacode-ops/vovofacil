import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/services/medicine_scheduler.dart';
import 'package:vovofacil/services/notification_background.dart';

class LocalNotificationScheduler implements MedicineScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'remedios';
  static const String channelName = 'Horário dos remédios';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Foreground taps. The background isolate uses [notificationTapBackground].
  void Function(String? actionId, String? payload)? onResponse;

  @override
  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
      }

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_notify'),
        ),
        onDidReceiveNotificationResponse: (response) {
          onResponse?.call(response.actionId, response.payload);
        },
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );
      _ready = true;

      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final response = launch?.notificationResponse;
        onResponse?.call(response?.actionId, response?.payload);
      }
    } catch (_) {
      _ready = false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> sync(List<Medicine> medicines) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAllPendingNotifications();
      for (final medicine in medicines) {
        for (final time in medicine.times) {
          if (!isValidTime(time)) continue;
          await _schedule(medicine, time);
        }
      }
    } catch (_) {}
  }

  Future<void> _schedule(Medicine medicine, String time) async {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final body = 'Hora de tomar ${medicine.name}';
    await _plugin.zonedSchedule(
      id: notificationIdFor(medicine.id, time),
      title: 'Hora do remédio',
      body: body,
      scheduledDate: _nextInstance(hour, minute),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'Aviso na hora de tomar o remédio',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_stat_notify',
          category: AndroidNotificationCategory.reminder,
          styleInformation: BigTextStyleInformation(body),
          actions: const [
            AndroidNotificationAction(
              tookActionId,
              'TOMEI',
              showsUserInterface: false,
              cancelNotification: true,
            ),
          ],
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: tookPayload(medicine.id, time),
    );
  }

  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
