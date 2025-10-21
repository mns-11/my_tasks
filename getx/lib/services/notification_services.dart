import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Callback types for notifications
typedef SelectNotificationCallback = void Function(String? payload);
typedef DidReceiveNotificationResponseCallback = void Function(
    NotificationResponse response);

class NotifyHelper {
  static final NotifyHelper _instance = NotifyHelper._internal();
  factory NotifyHelper() => _instance;
  NotifyHelper._internal();

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  // Initialize the plugin
  Future<void> initialize({
    required SelectNotificationCallback onSelectNotification,
    required DidReceiveNotificationResponseCallback onDidReceiveNotificationResponse,
  }) async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    
    // Initialize timezone data for scheduled notifications
    tz.initializeTimeZones();

    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      notificationCategories: [
        DarwinNotificationCategory(
          'task_reminder',
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain('snooze', 'تأجيل'),
            DarwinNotificationAction.plain('complete', 'إكمال'),
          ],
        ),
      ],
    );

    // Initialize settings for all platforms
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    // Initialize the plugin
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          debugPrint('Notification tapped: ${response.payload}');
          onSelectNotification(response.payload);
        }
        onDidReceiveNotificationResponse(response);
      },
    );

    // Create notification channels for Android
    await createNotificationChannels();
  }

  // Request notification permissions
  Future<bool> requestPermissions() async {
    try {
      bool? result;
      
      if (Platform.isAndroid) {
        // On Android, we'll just return true as we'll handle permissions in AndroidManifest.xml
        result = true;
      } else if (Platform.isIOS || Platform.isMacOS) {
        final iOSImplementation = flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        if (iOSImplementation != null) {
          result = await iOSImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
        }
      }
      
      debugPrint('Notification permissions granted: $result');
      return result ?? false;
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
      return false;
    }
  }

  // Create notification channels for Android
  Future<void> createNotificationChannels() async {
    if (Platform.isAndroid) {
      // High importance channel for task reminders
      const AndroidNotificationChannel channelHigh = AndroidNotificationChannel(
        'high_importance_channel',
        'تذكيرات المهام',
        description: 'قناة لتذكيرات المهام المهمة',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        showBadge: true,
      );

      // Default importance channel for general notifications
      const AndroidNotificationChannel channelDefault =
          AndroidNotificationChannel(
        'default_importance_channel',
        'الإشعارات العامة',
        description: 'قناة الإشعارات العامة للتطبيق',
        importance: Importance.defaultImportance,
      );

      final androidImplementation = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(channelHigh);
        await androidImplementation.createNotificationChannel(channelDefault);
      }
    }
  }

  // Show a simple notification
  Future<void> showSimpleNotification({
    int? id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'default_importance_channel',
      'الإشعارات العامة',
      channelDescription: 'قناة الإشعارات العامة للتطبيق',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
      macOS: iOSDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  // Schedule a notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    final tz.TZDateTime scheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'تذكيرات المهام',
      channelDescription: 'قناة لتذكيرات المهام المهمة',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'task_reminder',
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
      macOS: iOSDetails,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      platformDetails,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  // Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  // Get pending notification count
  Future<int> getPendingNotificationCount() async {
    final pending = await getPendingNotifications();
    return pending.length;
  }
}
