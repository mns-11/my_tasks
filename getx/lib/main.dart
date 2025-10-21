import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:get_storage/get_storage.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'db/db_helper.dart';
import 'controllers/task_controller.dart';
import 'controllers/theme_controller.dart';
import 'services/app_notification_service.dart';
import 'services/theme_services.dart';
import 'ui/theme.dart';
import 'ui/pages/all_tasks_page.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Initialize timezone once
    tz.initializeTimeZones();
    
    // Initialize storage
    await GetStorage.init();
    
    // Initialize date formatting
    await initializeDateFormatting('ar_SA', null);
    
    // Initialize services
    final notificationService = AppNotificationService();
    await notificationService.init();
    Get.put<AppNotificationService>(notificationService, permanent: true);
    
    final themeService = ThemeServices();
    await themeService.init();
    Get.put<ThemeServices>(themeService, permanent: true);

    // Initialize database
    await DBHelper.initDb();
    
    // Initialize controllers
    Get.put(ThemeController());
    Get.put(TaskController());
    
    // Run the app
    runApp(const MyApp());
  } catch (e, stackTrace) {
    debugPrint('Fatal error during initialization: $e');
    debugPrint('Stack trace: $stackTrace');
    
    // Show error UI instead of crashing
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('حدث خطأ أثناء بدء التطبيق: ${e.toString()}')
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    
    return GetMaterialApp(
      title: 'My Notes',
      theme: Themes.lightTheme,
      darkTheme: Themes.darkTheme,
      themeMode: themeController.themeMode,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      builder: (context, child) {
        // Get the current locale
        final locale = Localizations.localeOf(context);
        // Set text direction based on language
        final isRTL = locale.languageCode == 'ar';
        
        return Directionality(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: const AllTasksPage(),
    );
  }
}