import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../widgets/task_list_item.dart';

class TaskListPage extends StatelessWidget {
  final bool showCompletedTasks;
  
  const TaskListPage({
    Key? key,
    this.showCompletedTasks = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    
    return Obx(() {
      final tasks = showCompletedTasks
          ? taskController.getTasksByCompletion(true)
          : taskController.getTasksByCompletion(false);

      if (tasks.isEmpty) {
        return Center(
          child: Text(
            showCompletedTasks
                ? 'لا توجد مهام مكتملة بعد'
                : 'لا توجد مهام حالية',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskListItem(
            task: task,
            isSelectionMode: false, // تعطيل التحديد في صفحة القائمة البسيطة
            isSelected: false,
            onSelectionToggle: () {}, // دالة فارغة
          );
        },
      );
    });
  }
}
