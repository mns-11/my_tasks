import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../lib/db/db_helper.dart';
import '../lib/models/task_model.dart';

void main() {
  setUpAll(() {
    // تهيئة sqflite للاختبار
    databaseFactory = databaseFactoryFfi;
    sqfliteFfiInit();
  });

  group('DBHelper Tests', () {
    test('Insert and retrieve a task', () async {
      // تهيئة قاعدة البيانات
      await DBHelper.initDb();

      // إنشاء مهمة جديدة
      final task = Task(
        id: 'test-1',
        title: 'Test Task',
        note: 'This is a test task',
        date: DateTime.now(),
        startTime: TimeOfDay(hour: 10, minute: 0),
        endTime: TimeOfDay(hour: 11, minute: 0),
        color: Colors.blue,
        reminderInterval: 15,
        repeat: 'لا يوجد تكرار',
        isCompleted: false,
      );

      // إدراج المهمة
      final insertResult = await DBHelper.insertTask(task);
      expect(insertResult, greaterThan(0));

      // استرجاع جميع المهام
      final tasks = await DBHelper.getTasks();
      expect(tasks.length, greaterThan(0));

      // التحقق من وجود المهمة المدرجة
      final retrievedTask = tasks.firstWhere((t) => t.id == 'test-1');
      expect(retrievedTask.title, 'Test Task');

      // حذف المهمة بعد الاختبار
      await DBHelper.deleteTask('test-1');
    });
  });
}
