import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'notification_services.dart';

class AppNotificationService extends GetxService {
  static AppNotificationService get to => Get.find<AppNotificationService>();
  late final NotifyHelper _notifyHelper;
  bool _isInitialized = false;
  final _initCompleter = Completer<void>();

  // Initialize method
  Future<AppNotificationService> init() async {
    if (_isInitialized) return this;
    
    try {
      // Initialize timezone data
      tz_data.initializeTimeZones();
      
      _notifyHelper = NotifyHelper();
      
      // Initialize notifications in the background
      await _initializeNotifications();
      
      _isInitialized = true;
      _initCompleter.complete();
      return this;
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing notification service: $e');
      debugPrint('Stack trace: $stackTrace');
      _initCompleter.completeError(e, stackTrace);
      rethrow;
    }
  }
  
  Future<void> _initializeNotifications() async {
    try {
      await _notifyHelper.initialize(
        onSelectNotification: (String? payload) {
          debugPrint('Notification tapped with payload: $payload');
        },
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification response: ${response.payload}');
        },
      );
      
      // Clear all pending notifications on app start
      await _notifyHelper.flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error in notification initialization: $e');
    }
  }
  
  // Wait for initialization to complete
  Future<void> ensureInitialized() async {
    if (!_isInitialized) {
      await _initCompleter.future;
    }
  }

  // Initialize notifications
  Future<void> initializeNotifications() async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      // Already initialized in init()
      return;
    }
  }

  // Getter for notifyHelper
  NotifyHelper get notifyHelper => _notifyHelper;

  // Show a task created notification
  Future<void> taskCreated(String taskTitle) async {
    await showNotification(
      title: 'تم إنشاء مهمة جديدة',
      body: 'تمت إضافة: $taskTitle',
    );
  }

  // Show a task updated notification
  Future<void> taskUpdated(String taskTitle) async {
    await showNotification(
      title: 'تم تحديث المهمة',
      body: 'تم تحديث: $taskTitle',
    );
  }

  // Show a task deleted notification
  Future<void> taskDeleted(String taskTitle) async {
    await showNotification(
      title: 'تم حذف المهمة',
      body: 'تم حذف: $taskTitle',
    );
  }

  // Schedule a task reminder
  Future<void> scheduleTaskReminder({
    required String taskId,
    required String taskTitle,
    required DateTime scheduledTime,
  }) async {
    try {
      // Ensure the service is initialized
      await ensureInitialized();
      
      final androidDetails = const AndroidNotificationDetails(
        'task_reminder_channel',
        'تذكيرات المهام',
        channelDescription: 'إشعارات تذكير بالمواعيد النهائية للمهام',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );
      
      final iosDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // Convert to local timezone
      final scheduledDate = tz.TZDateTime.from(scheduledTime, tz.local);
      
      // Cancel any existing notification for this task
      await _notifyHelper.flutterLocalNotificationsPlugin.cancel(taskId.hashCode);
      
      await _notifyHelper.flutterLocalNotificationsPlugin.zonedSchedule(
        taskId.hashCode, // Unique ID based on task ID
        '⏰ موعد استحقاق المهمة',
        '📌 $taskTitle',
        scheduledDate.isAfter(tz.TZDateTime.now(tz.local)) 
            ? scheduledDate 
            : tz.TZDateTime.now(tz.local).add(const Duration(seconds: 1)),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: taskId,
      );
      
      debugPrint('✅ تم جدولة الإشعار للمهمة: $taskTitle في $scheduledDate');
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في جدولة التذكير: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Schedule daily reminder for incomplete tasks
  Future<void> scheduleDailyIncompleteTasksReminder() async {
    try {
      await ensureInitialized();

      // Schedule for 8 PM every day
      final now = tz.TZDateTime.now(tz.local);
      final scheduledTime = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        20, // 8 PM
        0,
        0,
      );

      // If it's already past 8 PM today, schedule for tomorrow
      final finalScheduledTime = scheduledTime.isBefore(now)
          ? scheduledTime.add(const Duration(days: 1))
          : scheduledTime;

      final androidDetails = const AndroidNotificationDetails(
        'daily_reminder_channel',
        'تذكير يومي بالمهام',
        channelDescription: 'تذكير يومي بالمهام غير المكتملة',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );

      final iosDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Cancel any existing daily reminder
      await _notifyHelper.flutterLocalNotificationsPlugin.cancel(999999); // Special ID for daily reminder

      await _notifyHelper.flutterLocalNotificationsPlugin.zonedSchedule(
        999999, // Special ID for daily reminder
        '📋 تذكير يومي بالمهام',
        'تفقد مهامك غير المكتملة لليوم',
        finalScheduledTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_reminder',
      );

      debugPrint('✅ تم جدولة التذكير اليومي في: $finalScheduledTime');
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في جدولة التذكير اليومي: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Show a simple notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      // Ensure the service is initialized
      await ensureInitialized();

      final androidDetails = const AndroidNotificationDetails(
        'task_channel',
        'إشعارات المهام',
        channelDescription: 'إشعارات المهام المكتملة',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );

      final iosDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _notifyHelper.flutterLocalNotificationsPlugin.show(
        notificationId,
        title,
        body,
        details,
        payload: payload,
      );

      debugPrint('📤 تم عرض الإشعار: $title');
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في عرض الإشعار: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Show daily reminder with incomplete tasks
  Future<void> showDailyIncompleteTasksReminder(List<String> incompleteTasks) async {
    try {
      await ensureInitialized();

      String body;
      if (incompleteTasks.isEmpty) {
        body = 'ليس لديك مهام غير مكتملة اليوم! رائع! 🎉';
      } else if (incompleteTasks.length == 1) {
        body = 'لديك مهمة واحدة غير مكتملة اليوم:\n• ${incompleteTasks[0]}';
      } else {
        body = 'لديك ${incompleteTasks.length} مهام غير مكتملة اليوم:\n${incompleteTasks.map((task) => '• $task').join('\n')}';
      }

      final androidDetails = const AndroidNotificationDetails(
        'daily_reminder_channel',
        'تذكير يومي بالمهام',
        channelDescription: 'تذكير يومي بالمهام غير المكتملة',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );

      final iosDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifyHelper.flutterLocalNotificationsPlugin.show(
        999999,
        '📋 تذكير يومي بالمهام',
        body,
        details,
        payload: 'daily_reminder',
      );

      debugPrint('📤 تم عرض التذكير اليومي: ${incompleteTasks.length} مهام غير مكتملة');
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في عرض التذكير اليومي: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }
}