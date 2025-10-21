class Task {
  int? id;
  String? title;
  String? note;
  String? description;
  int isCompleted;
  String? date;
  DateTime? startTime;
  DateTime? endTime;
  int? color;
  int? remind;
  String? repeat;
  String? recurrence;
  int? reminderMinutes;
  DateTime? createdAt;
  DateTime? updatedAt;

  Task({
    this.id,
    required this.title,
    this.note = '',
    this.description = '',
    this.isCompleted = 0,
    this.date, // إزالة القيمة الافتراضية للسماح بتمرير قيمة محددة
    this.startTime,
    this.endTime,
    this.color = 0,
    this.remind = 5,
    this.repeat = 'لا يوجد',
    this.recurrence,
    this.reminderMinutes = 15,
    this.createdAt,
    this.updatedAt,
  }) {
    final now = DateTime.now();
    createdAt ??= now;
    updatedAt ??= now;
    // لا نحتاج لتوليد التاريخ هنا لأنه سيتم تمريره من الخارج
  }

  // Convert Task to Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'description': description,
      'isCompleted': isCompleted,
      'date': date,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'color': color,
      'remind': remind,
      'repeat': repeat,
      'recurrence': recurrence,
      'reminderMinutes': reminderMinutes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create Task from Map
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      note: json['note'],
      description: json['description'],
      isCompleted: json['isCompleted'] ?? 0,
      date: json['date'],
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      color: json['color'],
      remind: json['remind'],
      repeat: json['repeat'],
      recurrence: json['recurrence'],
      reminderMinutes: json['reminderMinutes'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Copy with method for immutability
  Task copyWith({
    int? id,
    String? title,
    String? note,
    String? description,
    int? isCompleted,
    String? date,
    DateTime? startTime,
    DateTime? endTime,
    int? color,
    int? remind,
    String? repeat,
    String? recurrence,
    int? reminderMinutes,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      remind: remind ?? this.remind,
      repeat: repeat ?? this.repeat,
      recurrence: recurrence ?? this.recurrence,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      createdAt: this.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // Get due date as DateTime
  DateTime? get dueDate {
    if (date == null || startTime == null) return null;
    final dateTimeStr = '${date!} ${startTime!}';
    return DateTime.tryParse(dateTimeStr);
  }

  // Check if task has a reminder
  bool get hasReminder => remind != null && remind! > 0;
}
