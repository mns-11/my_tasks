import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/task_controller.dart';
import '../../models/task.dart';
import '../../services/theme_services.dart';
import 'all_tasks_page.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({Key? key}) : super(key: key);

  @override
  _AddTaskPageState createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Form fields
  Color _selectedColor = const Color(0xFF6366f1); // Indigo
  String? _startTime;
  String? _endTime;
  String? _recurrence;
  int? _reminderMinutes;
  DateTime _selectedDate = DateTime.now();

  // Animation controllers
  late AnimationController _colorAnimationController;
  late Animation<double> _colorAnimation;

  // Enhanced color palette
  static const List<Color> _taskColors = [
    Color(0xFF6366f1), // Indigo
    Color(0xFF8b5cf6), // Purple
    Color(0xFF06b6d4), // Cyan
    Color(0xFF10b981), // Emerald
    Color(0xFFf59e0b), // Amber
    Color(0xFFef4444), // Red
    Color(0xFFec4899), // Pink
    Color(0xFF84cc16), // Lime
  ];

  // Recurrence options
  static const List<Map<String, String>> _recurrenceOptions = [
    {'value': 'none', 'label': 'لا يوجد تكرار'},
    {'value': 'daily', 'label': 'يومي'},
    {'value': 'weekly', 'label': 'أسبوعي'},
    {'value': 'monthly', 'label': 'شهري'},
    {'value': 'yearly', 'label': 'سنوي'},
  ];

  // Reminder options (in minutes)
  static const List<Map<String, dynamic>> _reminderOptions = [
    {'value': 5, 'label': 'قبل 5 دقائق'},
    {'value': 15, 'label': 'قبل 15 دقيقة'},
    {'value': 30, 'label': 'قبل 30 دقيقة'},
    {'value': 60, 'label': 'قبل ساعة'},
    {'value': 1440, 'label': 'قبل يوم'},
  ];

  @override
  void initState() {
    super.initState();
    _colorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _colorAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _colorAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    // تعيين قيمة ابتدائية لوقت البداية والنهاية
    final now = TimeOfDay.now();
    _startTime = _formatTime(now);
    _endTime = _formatTime(now.replacing(hour: now.hour + 1));
  }

  @override
  void dispose() {
    _colorAnimationController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Convert time string to TimeOfDay
  TimeOfDay _stringToTimeOfDay(String timeStr) {
    // يجب استخدام اللغة العربية 'ar' لتنسيق الوقت إذا كان الناتج بتنسيق عربي
    // لكن الأفضل دائماً هو استخدام تنسيق ثابت مثل 'HH:mm' أو 'h:mm a' للحفظ والتحويل.
    // نظراً لأن الكود يستخدم DateFormat.jm('ar')، سنبقى عليه مع افتراض أنه يعمل بشكل صحيح للتحويل
    final timeFormat = DateFormat.jm('ar');
    final dateTime = timeFormat.parse(timeStr);
    return TimeOfDay.fromDateTime(dateTime);
  }

  // Format TimeOfDay to display string
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    // التأكد من استخدام اللغة العربية 'ar' إذا كان العرض بالعربية
    return DateFormat.jm('ar').format(dateTime);
  }

  // Show time picker dialog
  Future<void> _selectTime(
    BuildContext context, {
    required bool isStartTime,
  }) async {
    final theme = Theme.of(context); // تم إضافة هذه السطر
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.primaryColor, // تم استخدام theme
              onPrimary: Colors.white,
              surface: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[850]!
                  : Colors.white,
              onSurface: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final timeStr = _formatTime(picked);
        if (isStartTime) {
          _startTime = timeStr;
        } else {
          _endTime = timeStr;
        }
      });
    }
  }

  // Show date picker dialog
  Future<void> _selectDate(BuildContext context) async {
    final theme = Theme.of(context); // تم إضافة هذه السطر
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.primaryColor, // تم استخدام theme
              onPrimary: Colors.white,
              surface: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[850]!
                  : Colors.white,
              onSurface: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Show recurrence picker
  void _selectRecurrence() {
    final theme = Theme.of(context); // تم إضافة هذه السطر
    final isDarkMode =
        theme.brightness == Brightness.dark; // تم إضافة هذه السطر

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode
          ? const Color(0xFF262626)
          : Colors.white, // تم تصحيح الخلفية
      shape: const RoundedRectangleBorder(
        // تم إضافة شكل الحواف
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  // تم إزالة const
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'اختر نوع التكرار',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white
                          : Colors.black, // تم تصحيح اللون
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: _recurrenceOptions.length,
                  itemBuilder: (context, index) {
                    final option = _recurrenceOptions[index];
                    final description = _getRecurrenceDescription(option['value']);

                    return ListTile(
                      title: Text(
                        '${option['label']} $description',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.white70
                              : Colors.black87, // تم تصحيح اللون
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _recurrence = option['value'];
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Show reminder picker
  void _selectReminderTime() {
    final theme = Theme.of(context); // تم إضافة هذه السطر
    final isDarkMode =
        theme.brightness == Brightness.dark; // تم إضافة هذه السطر

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode
          ? const Color(0xFF262626)
          : Colors.white, // تم تصحيح الخلفية
      shape: const RoundedRectangleBorder(
        // تم إضافة شكل الحواف
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            // تم وضع SingleChildScrollView
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  // تم إزالة const
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'اختر وقت التذكير',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white
                          : Colors.black, // تم تصحيح اللون
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: _reminderOptions.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        _reminderOptions[index]['label'],
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.white70
                              : Colors.black87, // تم تصحيح اللون
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _reminderMinutes = _reminderOptions[index]['value'];
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build a custom text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: GoogleFonts.cairo(
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: GoogleFonts.cairo(
            color: isDarkMode ? Colors.white54 : Colors.black45,
          ),
          labelStyle: GoogleFonts.cairo(
            color: theme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
          prefixIcon: Icon(icon, color: theme.primaryColor),
          filled: true,
          fillColor: isDarkMode ? const Color(0xFF262626) : Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: theme.primaryColor.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: theme.primaryColor, width: 2.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 2.5),
          ),
        ),
      ),
    );
  }

  // دالة للحصول على النص التوضيحي للتكرار
  String _getRecurrenceDescription(String? recurrence) {
    if (recurrence == null || recurrence == 'none') return '';

    switch (recurrence) {
      case 'daily':
        return '(تظهر يومياً)';
      case 'weekly':
        return '(تظهر أسبوعياً)';
      case 'monthly':
        return '(تظهر شهرياً)';
      case 'yearly':
        return '(تظهر سنوياً)';
      default:
        return '';
    }
  }

  // Save the task
  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      if (_startTime == null || _endTime == null) {
        Get.snackbar(
          'خطأ',
          'الرجاء تحديد وقت البداية والنهاية',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Parse start and end times
      final startTime = _stringToTimeOfDay(_startTime!);
      final endTime = _stringToTimeOfDay(_endTime!);

      // Create date time objects using the selected date and parsed times
      final startDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        startTime.hour,
        startTime.minute,
      );

      final endDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        endTime.hour,
        endTime.minute,
      );

      // Validate that end time is after start time
      if (endDateTime.isBefore(startDateTime)) {
        Get.snackbar(
          'خطأ',
          'وقت النهاية يجب أن يكون بعد وقت البداية',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // تم تصحيح Task Model: يجب تمرير endTime لأنه جزء أساسي من المهمة
      final taskController = Get.find<TaskController>();
      
      // حفظ مهمة واحدة فقط بدلاً من عدة مهمات متكررة
      final taskDateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

      final task = Task(
        title: _titleController.text,
        note: _descriptionController.text,
        description: _descriptionController.text,
        date: taskDateStr,
        startTime: startDateTime,
        endTime: endDateTime,
        color: _selectedColor.value,
        reminderMinutes: _reminderMinutes,
        recurrence: _recurrence ?? 'none',
        isCompleted: 0,
      );
      
      // إضافة المهمة مرة واحدة فقط
      taskController.addTask(task);
      
      // الانتقال إلى صفحة إدارة المهام بعد حفظ المهمة
      Get.offAll(() => const AllTasksPage());
    }
  }

  // Build color picker widget
  Widget _buildColorPicker() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF262626) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette, color: theme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'لون المهمة',
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _taskColors.map((color) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                    _colorAnimationController.reset();
                    _colorAnimationController.forward();
                  });
                },
                child: AnimatedBuilder(
                  animation: _colorAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color
                              ? Colors.white
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: _selectedColor == color ? 8 : 4,
                            spreadRadius: _selectedColor == color ? 2 : 0,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Build date time picker widget
  Widget _buildDateTimePicker() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1f1f1f) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.primaryColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.calendar_today, color: theme.primaryColor),
            const SizedBox(height: 4),
            Text(
              // تم تعديل تنسيق عرض التاريخ ليناسب اللغة العربية
              DateFormat('d/M', 'ar').format(_selectedDate),
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
            ),
            Text(
              DateFormat('yyyy', 'ar').format(_selectedDate),
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build time picker widget
  Widget _buildTimePicker(String label, String? time, bool isStartTime) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _selectTime(context, isStartTime: isStartTime),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1f1f1f) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.primaryColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time ?? '--:--',
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: time != null
                    ? theme.primaryColor
                    : isDarkMode
                    ? Colors.white60
                    : Colors.black45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build recurrence picker widget
  Widget _buildRecurrencePicker() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: _selectRecurrence,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1f1f1f) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.primaryColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.repeat, color: theme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _recurrenceOptions.firstWhere(
                  (option) => option['value'] == (_recurrence ?? 'none'),
                  orElse: () => {'label': 'لا يوجد تكرار'},
                )['label']!,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: theme.primaryColor, size: 16),
          ],
        ),
      ),
    );
  }

  // Build reminder picker widget
  Widget _buildReminderPicker() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: _selectReminderTime,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1f1f1f) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.primaryColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.notifications_none, color: theme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _reminderMinutes != null
                    ? _reminderOptions.firstWhere(
                            (option) => option['value'] == _reminderMinutes,
                            orElse: () => {'label': 'لا يوجد تذكير'},
                          )['label']
                          as String
                    : 'لا يوجد تذكير',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: theme.primaryColor, size: 16),
          ],
        ),
      ),
    );
  }

  // Build save button widget
  Widget _buildSaveButton() {
    final theme = Theme.of(context);

    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.save, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              'حفظ المهمة',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
        appBar: AppBar(
          title: Text(
            'إضافة مهمة جديدة',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          backgroundColor: isDarkMode
              ? const Color(0xFF262626)
              : theme.primaryColor, // تم تعديل الخلفية
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          actions: [
            IconButton(
              icon: Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: Colors.white,
              ),
              onPressed: () {
                ThemeServices.to.switchTheme();
              },
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDarkMode
                  ? [const Color(0xFF1a1a1a), const Color(0xFF2d2d2d)]
                  : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add_task_rounded,
                          size: 48,
                          color: theme.primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'إضافة مهمة جديدة',
                          style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'أنشئ مهمة جديدة وقم بتخصيص تفاصيلها',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            color: isDarkMode ? Colors.white70 : Colors.black54,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Task Title
                  _buildTextField(
                    controller: _titleController,
                    label: 'عنوان المهمة',
                    hint: 'أدخل عنوان المهمة هنا...',
                    icon: Icons.title,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء إدخال عنوان للمهمة';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Description
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'وصف المهمة',
                    hint: 'أضف وصفاً مفصلاً للمهمة (اختياري)...',
                    icon: Icons.description,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 24),

                  // Color Picker
                  _buildColorPicker(),

                  const SizedBox(height: 24),

                  // Date and Time Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF262626)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.date_range, color: theme.primaryColor),
                            const SizedBox(width: 8),
                            Text(
                              'التاريخ والوقت',
                              style: GoogleFonts.cairo(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildDateTimePicker()),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTimePicker(
                                'البداية',
                                _startTime,
                                true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTimePicker(
                                'النهاية',
                                _endTime,
                                false,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Settings Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF262626)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.settings, color: theme.primaryColor),
                            const SizedBox(width: 8),
                            Text(
                              'الإعدادات',
                              style: GoogleFonts.cairo(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildRecurrencePicker(),
                        const SizedBox(height: 16),
                        _buildReminderPicker(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Save Button
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
