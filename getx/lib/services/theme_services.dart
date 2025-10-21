import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app_notification_service.dart';

class ThemeServices extends GetxService {
  static ThemeServices get to => Get.find<ThemeServices>();

  final _box = GetStorage();
  final _key = 'isDarkMode';
  late final AppNotificationService _notificationService;
  final RxBool _isDarkMode = false.obs;

  // Initialize the service
  Future<ThemeServices> init() async {
    _notificationService = Get.find<AppNotificationService>();
    _isDarkMode.value = _loadThemeFromBox();
    return this;
  }

  // Get the current theme mode
  ThemeMode get theme => _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  // Expose the dark mode state
  bool get isDarkMode => _isDarkMode.value;

  // Load theme from storage
  bool _loadThemeFromBox() => _box.read<bool>(_key) ?? false;

  // Toggle between light and dark theme
  Future<void> switchTheme() async {
    try {
      _isDarkMode.value = !_isDarkMode.value;
      await _box.write(_key, _isDarkMode.value);
      Get.changeThemeMode(_isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
      
      // Show notification
      final androidDetails = const AndroidNotificationDetails(
        'theme_channel',
        'تغيير السمة',
        channelDescription: 'إشعارات تغيير سمة التطبيق',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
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
      
      await _notificationService.notifyHelper.flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID
        'تم تغيير السمة',
        _isDarkMode.value 
            ? 'تم التبديل إلى الوضع الليلي'
            : 'تم التبديل إلى الوضع النهاري',
        details,
      );

      debugPrint('Theme changed to: ${_isDarkMode.value ? 'Dark' : 'Light'}');
    } catch (e) {
      debugPrint('Error switching theme: $e');
      // Don't rethrow to prevent app crash on theme change
    }
  }
}
