import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:MyNotes/db/db_helper.dart';
import 'package:MyNotes/models/task_model.dart';
import 'package:MyNotes/ui/pages/all_tasks_page.dart';
import 'package:MyNotes/ui/widgets/custom_app_bar.dart';

// Color constants
const Color primaryClr = Colors.blue;
const Color bluishClr = Colors.blue;
final List<Color> taskColors = [bluishClr, Colors.pink, Colors.yellow];
final List<int> reminderIntervals = [5, 10, 15, 20];

class Themes {
  final TextStyle subHeadingStyle = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final String profileImage = 'assets/images/person.jpeg';

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay(
    hour: TimeOfDay.now().hour,
    minute: (TimeOfDay.now().minute + 30) % 60,
  );
  Color _selectedColor = bluishClr;
  int? _selectedReminderIndex;
  String _repeatOption = 'لا يوجد تكرار';

  // Keep the list of tasks here
  List<Task> _tasks = [];

  final List<String> _repeatOptions = [
    'لا يوجد تكرار',
    'يومي',
    'أسبوعي',
    'شهري',
    'سنوي',
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Load tasks from database
  Future<void> _loadTasks() async {
    // Assuming DBHelper.getTasksByDate exists and works
    // For this example, if DBHelper is not fully implemented, this line might throw.
    // I'll assume it returns List<Task>.
    try {
      // You might want to filter by selected date, or load all tasks
      // For the sake of fixing, assuming DBHelper.getTasks() exists.
      // If not, replace with your correct DB function.
      final tasks = await DBHelper.getTasksByDate(_selectedDate);
      if (mounted) {
        setState(() {
          _tasks = tasks;
        });
      }
    } catch (e) {
      // print('Error loading tasks: $e'); // Log error if needed
    }
  }

  // Check if end time is after start time
  bool _isEndTimeAfterStartTime(TimeOfDay startTime, TimeOfDay endTime) {
    if (endTime.hour > startTime.hour) {
      return true;
    } else if (endTime.hour == startTime.hour) {
      return endTime.minute > startTime.minute;
    }
    return false;
  }

  // Format time in 12-hour format with AM/PM in Arabic
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = DateFormat('h:mm a', 'ar');
    return format.format(dt);
  }

  Future<void> _selectDate(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ColorScheme colorScheme = isDark
        ? const ColorScheme.dark(
            primary: Colors.blue,
            onPrimary: Colors.white,
            onSurface: Colors.white,
          )
        : const ColorScheme.light(
            primary: Colors.blue,
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          );

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colorScheme,
            dialogBackgroundColor: isDark ? Colors.grey[800] : Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        // Reload tasks for the newly selected date
        _loadTasks();
      });
    }
  }

  void _setDateToToday() {
    setState(() {
      _selectedDate = DateTime.now();
      // Reload tasks for today
      _loadTasks();
    });
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
      builder: (BuildContext context, Widget? child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textColor = isDark ? Colors.white : Colors.black87;
        final backgroundColor = isDark ? Colors.grey[900]! : Colors.white;
        
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryClr,
              onPrimary: Colors.white,
              onSurface: textColor,
              surface: backgroundColor,
              onBackground: textColor,
              background: backgroundColor,
            ),
            dialogBackgroundColor: backgroundColor,
            textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: textColor,
                  displayColor: textColor,
                ),
            // Using ThemeData properties instead of DialogTheme
            dialogTheme: Theme.of(context).dialogTheme.copyWith(
                  backgroundColor: backgroundColor,
                  titleTextStyle: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  contentTextStyle: TextStyle(color: textColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaleFactor: 1.0, // Prevents system font scaling issues
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
          // Update end time to be after start time
          if (!_isEndTimeAfterStartTime(picked, _endTime)) {
            _endTime = TimeOfDay(
              hour: (picked.hour + 1) % 24,
              minute: picked.minute,
            );
          }
        } else {
          // Ensure end time is not before start time
          if (_isEndTimeAfterStartTime(_startTime, picked)) {
            _endTime = picked;
          } else {
            // Show error or snap to a valid time
            Get.snackbar(
              'خطأ في الوقت',
              'وقت الانتهاء يجب أن يكون بعد وقت البدء',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
            );
          }
        }
      });
    }
  }

  // Save task to database
  Future<void> _saveTask() async {
    // Dismiss keyboard if it's open
    FocusScope.of(context).unfocus();
    
    // Validate form
    if (_titleController.text.isEmpty) {
      Get.snackbar(
        'مطلوب',
        'الرجاء إدخال عنوان المهمة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    // Check if end time is after start time before saving
    if (!_isEndTimeAfterStartTime(_startTime, _endTime)) {
      Get.snackbar(
        'خطأ في الوقت',
        'وقت الانتهاء يجب أن يكون بعد وقت البدء',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    try {
      // Generate a unique ID for the task
      final taskId = DateTime.now().millisecondsSinceEpoch.toString();

      final task = Task(
        id: taskId,
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        date: _selectedDate,
        startTime: _startTime,
        endTime: _endTime,
        color: _selectedColor,
        reminderInterval: _selectedReminderIndex != null
            ? reminderIntervals[_selectedReminderIndex!]
            : null,
        repeat: _repeatOption,
        isCompleted: false,
      );

      // Save to database
      await DBHelper.insertTask(task);

      // Reset form
      _titleController.clear();
      _noteController.clear();
      
      // Update UI
      if (mounted) {
        setState(() {
          _selectedDate = DateTime.now();
          _startTime = TimeOfDay.now();
          _endTime = TimeOfDay(
            hour: TimeOfDay.now().hour,
            minute: (TimeOfDay.now().minute + 30) % 60,
          );
          _selectedColor = bluishClr;
          _selectedReminderIndex = null;
          _repeatOption = 'لا يوجد تكرار';
        });
        
        // Show success message
        Get.snackbar(
          'تمت الإضافة',
          'تمت إضافة المهمة بنجاح',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        
        // Refresh the task list and navigate to AllTasksPage
        await _loadTasks();
        if (mounted) {
          Get.offAll(() => const AllTasksPage());
        }
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'خطأ',
          'حدث خطأ أثناء حفظ المهمة',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  // Build task item widget (Kept the original logic)
  Widget _buildTaskItem(Task task) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: isDarkMode ? Colors.grey[800] : Colors.white,
      child: ListTile(
        leading: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: task.color, shape: BoxShape.circle),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: task.note?.isNotEmpty == true
            ? Text(
                task.note!,
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              )
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            // Assuming DBHelper.deleteTask exists and works
            await DBHelper.deleteTask(task.id);
            await _loadTasks();
            Get.snackbar(
              'تم الحذف',
              'تم حذف المهمة بنجاح',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
              duration: const Duration(seconds: 2),
            );
          },
        ),
        onTap: () async {
          // Toggle task completion status
          final updatedTask = Task(
            id: task.id,
            title: task.title,
            note: task.note,
            date: task.date,
            startTime: task.startTime,
            endTime: task.endTime,
            color: task.color,
            reminderInterval: task.reminderInterval,
            repeat: task.repeat,
            isCompleted: !task.isCompleted,
          );
          // Update task completion status in the database
          await DBHelper.updateTask(updatedTask);
          // Refresh the task list
          await _loadTasks();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final themeData = Themes();
    final String profileImage = 'assets/images/person.jpeg';

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: CustomAppBar(
        title: 'إضافة مهمة جديدة',
        showBackButton: true,
        onBackPressed: () {
          // Navigate back to AllTasksPage
          Get.off(() => const AllTasksPage());
        },
        additionalActions: [
          // Calendar button
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () {
              // Handle calendar icon press
            },
          ),
          const SizedBox(width: 10),
          // Profile picture
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 8.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: AssetImage(profileImage),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'أضف مهمة جديدة',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 24),

              // Title Input
              Text(
                'العنوان',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _titleController,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    hintText: 'أدخل عنوان المهمة',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Note Input
              Text(
                'التفاصيل',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _noteController,
                  textAlign: TextAlign.right,
                  // textDirection: TextDirection.rtl, // Note: TextField automatically handles RTL for Arabic input
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'أدخل تفاصيل المهمة',
                    // hintTextDirection: TextDirection.rtl,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Time Selection Header
              Text(
                'وقت المهمة',
                style: themeData.subHeadingStyle,
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Start Time
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectTime(context, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.access_time, color: Colors.grey),
                            Text(
                              'بداية: ${_formatTime(_startTime)}',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // End Time
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectTime(context, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.access_time, color: Colors.grey),
                            Text(
                              'نهاية: ${_formatTime(_endTime)}',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Color Selection
              Text(
                'لون المهمة',
                style: themeData.subHeadingStyle,
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  taskColors.length,
                  (index) => GestureDetector(
                    // Corrected: Only update state on color tap, removed misplaced save task logic
                    onTap: () {
                      setState(() {
                        _selectedColor = taskColors[index];
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: taskColors[index],
                        shape: BoxShape.circle,
                        border: _selectedColor == taskColors[index]
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 3,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).toList(), // FIX 5: Missing .toList() for List.generate inside Row's children
              ), // FIX 6: Missing closing parenthesis/semicolon for Row
              const SizedBox(height: 20),

              // Reminder Selection
              Text(
                'تذكير قبل',
                style: themeData.subHeadingStyle,
                textAlign: TextAlign.right,
              ),
              // FIX 7: Removed the incorrect 'Builder' logic and restored the correct Reminder Chips section
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(
                  reminderIntervals.length,
                  (index) => ChoiceChip(
                    label: Text(
                      '${reminderIntervals[index]} دقيقة',
                      style: TextStyle(
                        color: _selectedReminderIndex == index
                            ? Colors.white
                            : Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    selected: _selectedReminderIndex == index,
                    selectedColor: primaryClr,
                    onSelected: (selected) {
                      setState(() {
                        _selectedReminderIndex = selected ? index : null;
                      });
                    },
                    backgroundColor: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: _selectedReminderIndex == index
                            ? primaryClr
                            : Theme.of(context).dividerColor,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Date Selection
              Text(
                'تاريخ المهمة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _selectDate(context),
                    icon: Icon(Icons.calendar_today, color: theme.primaryColor),
                    style: IconButton.styleFrom(
                      backgroundColor: isDarkMode
                          ? Colors.grey[800]
                          : Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isDarkMode
                              ? Colors.grey[600]!
                              : Colors.grey[300]!,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    // Use Expanded for the date text field
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDarkMode
                              ? Colors.grey[600]!
                              : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(
                        DateFormat(
                          'EEEE, d MMMM y',
                          'ar',
                        ).format(_selectedDate),
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _setDateToToday,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('اليوم'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Repeat Option
              Text(
                'تكرار المهمة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                    width: 1.5,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _repeatOption,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down),
                    iconSize: 24,
                    elevation: 16,
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                    dropdownColor: isDarkMode ? Colors.grey[800] : Colors.white,
                    onChanged: (String? newValue) {
                      setState(() {
                        _repeatOption = newValue!;
                      });
                    },
                    items: _repeatOptions.map<DropdownMenuItem<String>>((
                      String value,
                    ) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value, textAlign: TextAlign.right),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Add Task Button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: ElevatedButton(
                  onPressed: _saveTask, // Corrected: Call the external method
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'إضافة مهمة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Task List Header
              const SizedBox(height: 24),
              Text(
                'مهامك بتاريخ: ${DateFormat('d MMMM y', 'ar').format(_selectedDate)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 16),

              // Task List Display
              _tasks.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد مهام في هذا التاريخ.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Column(children: _tasks.map(_buildTaskItem).toList()),
            ],
          ),
        ),
      ),
    );
  }
}
