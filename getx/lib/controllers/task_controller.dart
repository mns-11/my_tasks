import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/task.dart';
import '../services/app_notification_service.dart';

class TaskController extends GetxController {
  final tasks = <Task>[].obs;
  final storage = GetStorage();
  late final AppNotificationService _notificationService;
  final _storageKey = 'tasks';

  @override
  void onInit() {
    super.onInit();
    _notificationService = Get.find<AppNotificationService>();
    loadTasks();
    _scheduleDailyReminder();
  }

  // Load tasks from storage
  Future<void> loadTasks() async {
    try {
      final tasksData = storage.read<List<dynamic>>(_storageKey);
      if (tasksData != null) {
        tasks.assignAll(tasksData.map((task) => Task.fromJson(task)).toList());
        _scheduleAllReminders();
      }
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تحميل المهام',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Save tasks to storage
  Future<void> _saveTasks() async {
    try {
      await storage.write(
        _storageKey,
        tasks.map((task) => task.toJson()).toList(),
      );
    } catch (e) {
      debugPrint('Error saving tasks: $e');
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء حفظ المهام',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Schedule all reminders for loaded tasks
  Future<void> _scheduleAllReminders() async {
    for (final task in tasks) {
      if (task.reminderMinutes != null && task.reminderMinutes! > 0 && task.date != null && task.startTime != null) {
        try {
          // Calculate reminder time (reminderMinutes before startTime)
          final reminderTime = task.startTime!.subtract(Duration(minutes: task.reminderMinutes!));
          await _notificationService.scheduleTaskReminder(
            taskId: task.id.toString(),
            taskTitle: task.title ?? 'مهمة',
            scheduledTime: reminderTime,
          );
        } catch (e) {
          debugPrint('Error scheduling reminder for task ${task.id}: $e');
        }
      }
    }
  }

  // Schedule daily reminder for incomplete tasks
  Future<void> _scheduleDailyReminder() async {
    try {
      await _notificationService.scheduleDailyIncompleteTasksReminder();
    } catch (e) {
      debugPrint('Error scheduling daily reminder: $e');
    }
  }

  // Add a new task
  Future<void> addTask(Task task) async {
    try {
      // Generate a new ID
      final newId = tasks.isEmpty ? 1 : (tasks.map((t) => t.id).reduce((a, b) => a! > b! ? a : b)! + 1);
      final newTask = task.copyWith(id: newId);

      tasks.add(newTask);
      await _saveTasks();

      // Show notification
      await _notificationService.taskCreated(newTask.title ?? 'مهمة جديدة');

      // Schedule reminder if needed
      if (newTask.reminderMinutes != null && newTask.reminderMinutes! > 0 && newTask.date != null && newTask.startTime != null) {
        try {
          // Calculate reminder time (reminderMinutes before startTime)
          final reminderTime = newTask.startTime!.subtract(Duration(minutes: newTask.reminderMinutes!));
          await _notificationService.scheduleTaskReminder(
            taskId: newTask.id.toString(),
            taskTitle: newTask.title ?? 'مهمة',
            scheduledTime: reminderTime,
          );
        } catch (e) {
          debugPrint('Error scheduling reminder for new task: $e');
        }
      }
    } catch (e) {
      debugPrint('Error adding task: $e');
      rethrow;
    }
  }

  // Toggle task completion status
  Future<void> toggleTaskStatus(int taskId) async {
    try {
      final index = tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final task = tasks[index];
        final isCompleted = task.isCompleted == 1 ? 0 : 1;
        final updatedTask = task.copyWith(
          isCompleted: isCompleted,
        );

        tasks[index] = updatedTask;
        await _saveTasks();

        // Show notification for task completion
        if (isCompleted == 1) {
          await _notificationService.showNotification(
            title: 'تم إكمال المهمة',
            body: 'تهانينا! لقد أتممت المهمة: ${updatedTask.title ?? 'غير معروف'}',
          );
        }
      }
    } catch (e) {
      debugPrint('Error toggling task status: $e');
      rethrow;
    }
  }

  // Get tasks by completion status (for today only for recurring tasks)
  List<Task> getTasksByCompletion(bool isCompleted) {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return tasks.where((task) {
      // First, filter by completion status
      if (isCompleted) {
        // If we want completed tasks, only return tasks with isCompleted = 1
        if (task.isCompleted != 1) {
          return false;
        }
      } else {
        // If we want incomplete tasks, only return tasks with isCompleted = 0
        if (task.isCompleted != 0) {
          return false;
        }
      }

      // For incomplete tasks, also check if they should appear today (regular tasks or recurring tasks)
      if (!isCompleted) {
        if (task.date == todayStr) {
          return true; // Today's task
        }

        // For recurring tasks, check if they should appear today
        if (task.recurrence != null && task.recurrence != 'none' && task.startTime != null) {
          final originalTaskDate = DateTime(task.startTime!.year, task.startTime!.month, task.startTime!.day);
          final daysDifference = today.difference(originalTaskDate).inDays;

          switch (task.recurrence) {
            case 'daily':
              return true; // Daily tasks appear every day
            case 'weekly':
              return daysDifference % 7 == 0; // Weekly tasks appear every 7 days
            case 'monthly':
              return originalTaskDate.day == today.day; // Monthly tasks appear on the same day each month
            case 'yearly':
              return originalTaskDate.month == today.month && originalTaskDate.day == today.day; // Yearly tasks appear on the same date each year
            default:
              return false;
          }
        }

        return false;
      }

      // For completed tasks, return all that match the completion status
      return true;
    }).toList();
  }

  // Get tasks for a specific date (including recurring tasks that should appear on that date)
  List<Task> getTasksByDate(DateTime date) {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return tasks.where((task) {
      // First check if it's a regular task for this exact date
      if (task.date == dateStr) {
        return true;
      }

      // Then check if it's a recurring task that should appear on this date
      if (task.recurrence != null && task.recurrence != 'none' && task.startTime != null) {
        final originalTaskDate = DateTime(task.startTime!.year, task.startTime!.month, task.startTime!.day);
        final daysDifference = date.difference(originalTaskDate).inDays;

        switch (task.recurrence) {
          case 'daily':
            return true; // Daily tasks appear every day
          case 'weekly':
            return daysDifference % 7 == 0; // Weekly tasks appear every 7 days
          case 'monthly':
            return originalTaskDate.day == date.day; // Monthly tasks appear on the same day each month
          case 'yearly':
            return originalTaskDate.month == date.month && originalTaskDate.day == date.day; // Yearly tasks appear on the same date each year
          default:
            return false;
        }
      }

      return false;
    }).toList();
  }

  // Get today's incomplete tasks (including recurring tasks that should appear today)
  List<String> getTodaysIncompleteTasks() {
    final today = DateTime.now();
    final todayTasks = getTasksByDate(today);

    return todayTasks
        .where((task) => task.isCompleted == 0)
        .map((task) => task.title ?? 'مهمة بدون عنوان')
        .toList();
  }

  // Send daily reminder for incomplete tasks
  Future<void> sendDailyIncompleteTasksReminder() async {
    try {
      final incompleteTasks = getTodaysIncompleteTasks();
      await _notificationService.showDailyIncompleteTasksReminder(incompleteTasks);
    } catch (e) {
      debugPrint('Error sending daily reminder: $e');
    }
  }

  // Delete a task
  Future<void> deleteTask(int taskId) async {
    try {
      final index = tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        final task = tasks[index];
        tasks.removeAt(index);
        await _saveTasks();

        // Show notification for task deletion
        await _notificationService.taskDeleted(task.title ?? 'المهمة');
      }
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }
}
