import 'package:flutter/material.dart';

class Task {
  final String id;
  final String title;
  final String? note;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Color color;
  final int? reminderInterval; // in minutes
  final String repeat; // Task repetition option
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.note,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.color,
    this.reminderInterval,
    this.repeat = 'لا يوجد تكرار',
    this.isCompleted = false,
  });

  // Convert Task to Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'date': date.toIso8601String(),
      'startTime': '${startTime.hour}:${startTime.minute}',
      'endTime': '${endTime.hour}:${endTime.minute}',
      'color': color.value,
      'reminderInterval': reminderInterval,
      'repeat': repeat,
      'isCompleted': isCompleted ? 1 : 0, // تحويل bool إلى int
    };
  }

  // Create Task from Map
  factory Task.fromJson(Map<String, dynamic> json) {
    final startTimeParts = (json['startTime'] as String).split(':');
    final endTimeParts = (json['endTime'] as String).split(':');
    
    return Task(
      id: json['id'],
      title: json['title'],
      note: json['note'],
      date: DateTime.parse(json['date']),
      repeat: json['repeat'] ?? 'لا يوجد تكرار',
      startTime: TimeOfDay(
        hour: int.parse(startTimeParts[0]),
        minute: int.parse(startTimeParts[1]),
      ),
      endTime: TimeOfDay(
        hour: int.parse(endTimeParts[0]),
        minute: int.parse(endTimeParts[1]),
      ),
      color: Color(json['color']),
      reminderInterval: json['reminderInterval'],
      isCompleted: (json['isCompleted'] as int) == 1, // تحويل int إلى bool
    );
  }

  // Create a copy of the task with updated fields
  Task copyWith({
    String? id,
    String? title,
    String? note,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    Color? color,
    int? reminderInterval,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      reminderInterval: reminderInterval ?? this.reminderInterval,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
