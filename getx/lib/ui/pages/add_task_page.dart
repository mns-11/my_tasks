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
  final String profileImage = 'assets/images/person.jpeg';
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
  
  // Task colors
  static const List<Color> _taskColors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.pink,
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

  // Show date picker dialog
  Future<void> _selectDate(BuildContext context, {required bool isStartTime}) async {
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

    if (picked != null) {
      setState(() {
        // Update the selected date
        _selectedDate = picked;
        _isToday = _isSameDay(picked, DateTime.now());
        
        // If we already have a time selected, update it with the new date
        if (isStartTime && _startTime != null) {
          _startTime = _formatTime(TimeOfDay.fromDateTime(picked));
        } else if (_endTime != null) {
          _endTime = _formatTime(TimeOfDay.fromDateTime(picked));
        }
      });
    }
  }
  
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
  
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

      // Create the task with the selected color
      final task = Task(
        title: _titleController.text,
        description: _descriptionController.text,
        color: _selectedColor.value, // This saves the color as an integer
        startTime: startDateTime,
        recurrence: _recurrence,
        reminderMinutes: _reminderMinutes,
        isCompleted: 0,
        createdAt: DateTime.now(),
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
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 4.0, top: 4.0, bottom: 4.0),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage(profileImage),
              ),
            ),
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
                
                // Start Time
                Card(
                  elevation: 2,
                  child: ListTile(
                    title: Text(_startTime ?? 'حدد وقت البداية'),
                    leading: const Icon(Icons.access_time),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _selectTime(context, isStartTime: true),
                  ),
                ),
                const SizedBox(height: 8),
                
                // End Time
                Card(
                  elevation: 2,
                  child: ListTile(
                    title: Text(_endTime ?? 'حدد وقت النهاية'),
                    leading: const Icon(Icons.access_time),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _selectTime(context, isStartTime: false),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Date Picker
                Card(
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      _isToday 
                          ? 'اليوم - ${DateFormat.yMMMd('ar').format(_selectedDate)}' 
                          : DateFormat.yMMMd('ar').format(_selectedDate),
                    ),
                    leading: const Icon(Icons.calendar_today),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _selectDate(context, isStartTime: true),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Color Picker
                const Text('اختر لونًا:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _taskColors.length,
                    itemBuilder: (context, index) {
                      final color = _taskColors[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                            // Show a quick feedback when color is selected
                            Get.snackbar(
                              'تم اختيار اللون',
                              '',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: color,
                              colorText: Colors.white,
                              duration: const Duration(milliseconds: 500),
                            );
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: _selectedColor == color
                                ? Border.all(color: Colors.black, width: 2)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                
                // Recurrence
                Card(
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      _recurrence != null
                          ? _recurrenceOptions.firstWhere(
                              (option) => option['value'] == _recurrence)['label']!
                          : 'اختر التكرار',
                    ),
                    leading: const Icon(Icons.repeat),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: _selectRecurrence,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Reminder
                Card(
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      _reminderMinutes != null
                          ? _reminderOptions.firstWhere(
                              (option) => option['value'] == _reminderMinutes)['label']
                          : 'إضافة تذكير',
                    ),
                    leading: const Icon(Icons.notifications_none),
                    trailing: const Icon(Icons.arrow_forward_ios),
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
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'حفظ المهمة',
                    style: TextStyle(fontSize: 16),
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
