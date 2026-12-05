import 'package:cloud_firestore/cloud_firestore.dart';

class SubTask {
  final String id;
  final String title;
  final bool isCompleted;

  SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'done': isCompleted,
      'isCompleted': isCompleted,
    };
  }

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: (map['id'] ?? '').toString(),
      title: map['title'] ?? '',
      isCompleted: map['done'] ?? map['isCompleted'] ?? false,
    );
  }

  SubTask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TaskModel {
  final String id;
  final String title;
  final String note;
  final String category; // 'Học tập' hoặc 'Cuộc sống'
  final String dateLabel; // 'Hôm nay', 'Ngày mai', 'Tuần sau'
  final String time; // '06:30', '09:00', '14:00', ...
  final String priority; // 'high', 'medium', 'low'
  final bool remind;
  final String remindText; // 'Trước 15 phút'
  final bool isCompleted;
  final List<SubTask> subtasks;
  final DateTime? dueDate;
  final DateTime createdAt;
  final String userId;

  TaskModel({
    required this.id,
    required this.title,
    this.note = '',
    required this.category,
    this.dateLabel = 'Hôm nay',
    this.time = '09:00',
    this.priority = 'medium',
    this.remind = true,
    this.remindText = 'Trước 15 phút',
    this.isCompleted = false,
    this.subtasks = const [],
    this.dueDate,
    required this.createdAt,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'category': category,
      'dateLabel': dateLabel,
      'time': time,
      'priority': priority,
      'remind': remind,
      'remindText': remindText,
      'done': isCompleted,
      'isCompleted': isCompleted,
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
    };
  }

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TaskModel.fromJson({...data, 'id': doc.id});
  }

  /// Parse dữ liệu từ JSON REST API (/mock/teach/tasks) hoặc Map của Firestore
  factory TaskModel.fromJson(Map<String, dynamic> data, {String defaultUserId = 'guest_user'}) {
    final rawSubtasks = data['subtasks'] as List<dynamic>? ?? [];

    String rawCategory = (data['category'] ?? 'Học tập').toString();
    if (rawCategory == 'study') rawCategory = 'Học tập';
    if (rawCategory == 'life') rawCategory = 'Cuộc sống';

    DateTime parsedCreatedAt = DateTime.now();
    if (data['createdAt'] is Timestamp) {
      parsedCreatedAt = (data['createdAt'] as Timestamp).toDate();
    } else if (data['createdAt'] is String) {
      parsedCreatedAt = DateTime.tryParse(data['createdAt']) ?? DateTime.now();
    }

    DateTime? parsedDueDate;
    if (data['dueDate'] is Timestamp) {
      parsedDueDate = (data['dueDate'] as Timestamp).toDate();
    } else if (data['date'] is String) {
      parsedDueDate = DateTime.tryParse(data['date']);
    }

    return TaskModel(
      id: (data['id'] ?? '').toString(),
      title: (data['title'] ?? '').toString(),
      note: (data['note'] ?? '').toString(),
      category: rawCategory,
      dateLabel: (data['dateLabel'] ?? 'Hôm nay').toString(),
      time: (data['time'] ?? '09:00').toString(),
      priority: (data['priority'] ?? 'medium').toString(),
      remind: data['remind'] is bool ? data['remind'] as bool : true,
      remindText: (data['remindText'] ?? 'Trước 15 phút').toString(),
      isCompleted: (data['isCompleted'] ?? data['done'] ?? false) == true,
      subtasks: rawSubtasks
          .whereType<Map>()
          .map((e) => SubTask.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      dueDate: parsedDueDate,
      createdAt: parsedCreatedAt,
      userId: (data['userId'] ?? defaultUserId).toString(),
    );
  }

  TaskModel copyWith({
    String? title,
    String? note,
    String? category,
    String? dateLabel,
    String? time,
    String? priority,
    bool? remind,
    String? remindText,
    bool? isCompleted,
    List<SubTask>? subtasks,
    DateTime? dueDate,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      dateLabel: dateLabel ?? this.dateLabel,
      time: time ?? this.time,
      priority: priority ?? this.priority,
      remind: remind ?? this.remind,
      remindText: remindText ?? this.remindText,
      isCompleted: isCompleted ?? this.isCompleted,
      subtasks: subtasks ?? this.subtasks,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      userId: userId,
    );
  }
}
