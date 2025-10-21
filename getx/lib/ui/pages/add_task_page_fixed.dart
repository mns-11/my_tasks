import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../controllers/task_controller.dart';
import '../../models/task.dart';
import '../../services/theme_services.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({Key? key}) : super(key: key);

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  // Form fields
  Color _selectedColor = Colors.blue;
  String? _startTime;
  String? _endTime;
  String? _recurrence;
  int? _reminderMinutes;
  DateTime _selectedDate = DateTime.now();
  bool _isToday = true;
  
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
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Convert time string to TimeOfDay
  TimeOfDay _stringToTimeOfDay(String timeStr) {
    final timeFormat = DateFormat.jm('ar');
    final dateTime = timeFormat.parse(timeStr);
    return TimeOfDay.fromDateTime(dateTime);
  }

  // Format TimeOfDay to display string
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm('ar').format(dateTime);
  }

  // Show time picker dialog
  Future<void> _selectTime(BuildContext context, {required bool isStartTime}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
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
        _isToday = _isSameDay(picked, DateTime.now());
      });
    }
  }

  // Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Show recurrence picker
  void _selectRecurrence() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'اختر نوع التكرار',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: _recurrenceOptions.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        _recurrenceOptions[index]['label']!,
                        textAlign: TextAlign.right,
                      ),
                      onTap: () {
                        setState(() {
                          _recurrence = _recurrenceOptions[index]['value'];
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
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'اختر وقت التذكير',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
        );
      },
    );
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

      final task = Task(
        title: _titleController.text,
        description: _descriptionController.text,
        color: _selectedColor.value,
        startTime: startDateTime,
        endTime: endDateTime,
        recurrence: _recurrence,
        reminderMinutes: _reminderMinutes,
        isCompleted: 0,
        createdAt: DateTime.now(),
        date: '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
      );
      
      final taskController = Get.find<TaskController>();
      taskController.addTask(task);
      
      Get.back(result: true);
    }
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
          title: const Text('إضافة مهمة جديدة'),
          centerTitle: true,
          backgroundColor: isDarkMode ? Colors.grey[850] : theme.primaryColor,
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Task Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'عنوان المهمة',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال عنوان للمهمة';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'وصف المهمة',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                ),
                
                const SizedBox(height: 16),
                
                // Date Picker
                Card(
                  child: ListTile(
                    title: const Text('التاريخ'),
                    subtitle: Text(
                      '${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Start Time Picker
                Card(
                  child: ListTile(
                    title: const Text('وقت البداية'),
                    subtitle: Text(_startTime ?? 'لم يتم التحديد'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _selectTime(context, isStartTime: true),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // End Time Picker
                Card(
                  child: ListTile(
                    title: const Text('وقت النهاية'),
                    subtitle: Text(_endTime ?? 'لم يتم التحديد'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _selectTime(context, isStartTime: false),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Recurrence Picker
                Card(
                  child: ListTile(
                    title: const Text('التكرار'),
                    subtitle: Text(
                      _recurrenceOptions.firstWhere(
                        (option) => option['value'] == (_recurrence ?? 'none'),
                        orElse: () => {'label': 'لا يوجد تكرار'},
                      )['label']!,
                    ),
                    trailing: const Icon(Icons.repeat),
                    onTap: _selectRecurrence,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Reminder Picker
                Card(
                  child: ListTile(
                    title: const Text('التذكير'),
                    subtitle: Text(
                      _reminderMinutes != null
                          ? _reminderOptions.firstWhere(
                              (option) => option['value'] == _reminderMinutes,
                              orElse: () => {'label': 'لا يوجد تذكير'},
                            )['label'] as String
                          : 'لا يوجد تذكير',
                    ),
                    trailing: const Icon(Icons.notifications_none),
                    onTap: _selectReminderTime,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Save Button
                ElevatedButton(
                  onPressed: _saveTask,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'حفظ المهمة',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
