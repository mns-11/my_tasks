import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../services/theme_services.dart';
import '../widgets/task_list_item.dart';
import 'add_task_page_new.dart';
import 'tasks_by_date_page.dart';

class AllTasksPage extends StatefulWidget {
  const AllTasksPage({Key? key}) : super(key: key);

  @override
  State<AllTasksPage> createState() => _AllTasksPageState();
}

class _AllTasksPageState extends State<AllTasksPage> with TickerProviderStateMixin {
  final TaskController taskController = Get.find<TaskController>();
  bool showCompletedTasks = false; // false = نشطة, true = مكتملة
  bool _isSelectionMode = false; // وضع التحديد المتعدد
  Set<int> _selectedTasks = {}; // المهام المحددة

  final String profileImage = 'assets/images/person.jpeg';

  // Animation controllers for card animations
  late List<AnimationController> _animationControllers = [];
  late List<Animation<Offset>> _slideAnimations = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  @override
  void dispose() {
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeAnimations() {
    _animationControllers.clear();
    _slideAnimations.clear();
  }

  AnimationController _createAnimationController() {
    return AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..forward();
  }

  Animation<Offset> _createSlideAnimation(AnimationController controller) {
    return Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    ));
  }

  // وظائف التحديد المتعدد
  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedTasks.clear();
      }
    });
  }

  void _toggleTaskSelection(int taskId) {
    setState(() {
      if (_selectedTasks.contains(taskId)) {
        _selectedTasks.remove(taskId);
      } else {
        _selectedTasks.add(taskId);
      }
    });
  }

  void _selectAllTasks(List tasks) {
    setState(() {
      if (_selectedTasks.length == tasks.length) {
        _selectedTasks.clear();
      } else {
        _selectedTasks.addAll(tasks.map((task) => task.id).cast<int>());
      }
    });
  }

  Future<void> _deleteSelectedTasks() async {
    if (_selectedTasks.isEmpty) return;

    final confirmed = await _showDeleteConfirmationDialog();
    if (confirmed == true) {
      try {
        for (var taskId in _selectedTasks) {
          await taskController.deleteTask(taskId);
        }
        _toggleSelectionMode();
      } catch (e) {
        // تم حذف رسالة الخطأ
      }
    }
  }

  Future<bool?> _showDeleteConfirmationDialog() async {
    return Get.dialog<bool>(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          _selectedTasks.length == 1
            ? 'هل أنت متأكد من حذف هذه المهمة؟'
            : 'هل أنت متأكد من حذف ${_selectedTasks.length} مهمة؟'
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.grey[850] : theme.primaryColor,
        elevation: 0,
        title: Text(
          _isSelectionMode ? '${_selectedTasks.length} محدد' : 'إدارة المهام',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: _isSelectionMode
          ? IconButton(
              onPressed: _toggleSelectionMode,
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: 'إلغاء التحديد',
            )
          : null,
        actions: [
          if (!_isSelectionMode) ...[
            IconButton(
              onPressed: _toggleSelectionMode,
              icon: const Icon(Icons.select_all, color: Colors.white),
              tooltip: 'تحديد متعدد',
            ),
            IconButton(
              onPressed: () {
                Get.to(() => const TasksByDatePage());
              },
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              tooltip: 'عرض المهام حسب التاريخ',
            ),
            IconButton(
              onPressed: () {
                ThemeServices.to.switchTheme();
              },
              icon: Icon(
                isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                color: Colors.white,
              ),
              tooltip: isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 16.0),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: AssetImage(profileImage),
                ),
              ),
            ),
          ] else ...[
            IconButton(
              onPressed: () => _selectAllTasks(showCompletedTasks
                  ? taskController.getTasksByCompletion(true)
                  : taskController.getTasksByCompletion(false)),
              icon: Icon(
                _selectedTasks.length == (showCompletedTasks
                    ? taskController.getTasksByCompletion(true).length
                    : taskController.getTasksByCompletion(false).length)
                  ? Icons.select_all
                  : Icons.deselect,
                color: Colors.white,
              ),
              tooltip: _selectedTasks.length == (showCompletedTasks
                  ? taskController.getTasksByCompletion(true).length
                  : taskController.getTasksByCompletion(false).length)
                ? 'إلغاء تحديد الكل'
                : 'تحديد الكل',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // فلتر المهام
          Container(
            margin: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(25.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // زر المهام النشطة
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _changeFilter(false);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: !showCompletedTasks
                            ? theme.primaryColor
                            : Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(25.0),
                          bottomLeft: Radius.circular(25.0),
                        ),
                      ),
                      child: Text(
                        'النشطة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: !showCompletedTasks ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ),
                ),
                // زر المهام المكتملة
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _changeFilter(true);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: showCompletedTasks
                            ? theme.primaryColor
                            : Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(25.0),
                          bottomRight: Radius.circular(25.0),
                        ),
                      ),
                      child: Text(
                        'المكتملة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: showCompletedTasks ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // قائمة المهام
          Expanded(
            child: Obx(() {
              final tasks = showCompletedTasks
                  ? taskController.getTasksByCompletion(true)
                  : taskController.getTasksByCompletion(false);

              if (tasks.isEmpty) {
                return _buildEmptyState(showCompletedTasks);
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  // Create animation controller for each item
                  if (index >= _animationControllers.length) {
                    _animationControllers.add(_createAnimationController());
                    _slideAnimations.add(_createSlideAnimation(_animationControllers.last));
                  }

                  return AnimatedBuilder(
                    animation: _animationControllers[index],
                    builder: (context, child) {
                      return SlideTransition(
                        position: _slideAnimations[index],
                        child: TaskListItem(
                          task: tasks[index],
                          isSelectionMode: _isSelectionMode,
                          isSelected: _selectedTasks.contains(tasks[index].id),
                          onSelectionToggle: () => _toggleTaskSelection(tasks[index].id!),
                        ),
                      );
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
      // شريط الحذف الذي يظهر عند التحديد - تم نقله إلى bottomNavigationBar
      bottomNavigationBar: _isSelectionMode && _selectedTasks.isNotEmpty
        ? Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedTasks.length} مهمة محددة',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _deleteSelectedTasks,
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text(
                    'حذف',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          )
        : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Get.to(() => const AddTaskPage());
          if (result == true) {
            // Refresh the task list if a new task was added
            taskController.loadTasks();
          }
        },
        backgroundColor: theme.primaryColor,
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28.0),
      ),
    );
  }

  Widget _buildEmptyState(bool showCompleted) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showCompleted ? Icons.task_alt : Icons.assignment_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            showCompleted ? 'لا توجد مهام مكتملة' : 'لا توجد مهام نشطة',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            showCompleted
                ? 'أكمل بعض المهام لتظهر هنا'
                : 'اضغط على الزر الأخضر لإضافة مهمة جديدة',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _changeFilter(bool isCompleted) {
    if (showCompletedTasks != isCompleted) {
      // Reset animations when changing filter
      _initializeAnimations();
      setState(() {
        showCompletedTasks = isCompleted;
      });
    }
  }
}