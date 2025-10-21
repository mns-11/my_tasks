import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? additionalActions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final String? profileImage;
  final bool showThemeToggle;
  final bool showProfileImage;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.additionalActions,
    this.showBackButton = false,
    this.onBackPressed,
    this.profileImage = 'assets/images/person.jpeg',
    this.showThemeToggle = true,
    this.showProfileImage = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      backgroundColor: isDarkMode ? Colors.grey[850] : Theme.of(context).primaryColor,
      elevation: 0,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
              onPressed: onBackPressed ?? () => Get.back(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          : null,
      actions: [
        // Theme toggle button
        if (showThemeToggle)
          Obx(() {
            return IconButton(
              onPressed: themeController.toggleTheme,
              icon: Icon(
                themeController.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                color: Colors.white,
                size: 22,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              constraints: const BoxConstraints(),
              tooltip: themeController.isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            );
          }),

        // Profile Image
        if (showProfileImage && profileImage != null)
          Padding(
            padding: const EdgeInsets.only(left: 8.0, right: 12.0, top: 4.0, bottom: 4.0),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 17,
                backgroundImage: AssetImage(profileImage!), 
              ),
            ),
          ),

        // Additional actions if provided
        ...?additionalActions,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
