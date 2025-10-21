import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/theme_services.dart';

class ThemeController extends GetxController {
  final ThemeServices _themeService = ThemeServices.to;

  // Get the current theme mode
  bool get isDarkMode => _themeService.isDarkMode;

  // Get current theme mode
  ThemeMode get themeMode => _themeService.theme;

  // Toggle between light and dark theme
  Future<void> toggleTheme() async {
    await _themeService.switchTheme();
    
    // Show snackbar
    Get.snackbar(
      'تم تغيير السمة',
      isDarkMode ? 'تم التبديل إلى الوضع الليلي' : 'تم التبديل إلى الوضع النهاري',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isDarkMode ? Colors.grey[800] : Colors.blue,
      colorText: Colors.white,
    );
  }
}
