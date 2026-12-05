import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import 'task_service.dart';

/// Lớp API (REST API Service) chuẩn theo thiết kế bài tập Tuần 04 UTH SmartTasks:
/// - GET    /mock/teach/tasks        (Lấy danh sách công việc khi mở màn hình)
/// - GET    /mock/teach/tasks/{id}   (Lấy chi tiết 1 công việc khi bấm vào)
/// - POST   /mock/teach/tasks        (Tạo mới công việc)
/// - PATCH  /mock/teach/tasks/{id}   (Cập nhật công việc / Đánh dấu hoàn thành)
/// - DELETE /mock/teach/tasks/{id}   (Xóa công việc)
class TaskApiService {
  static final TaskApiService instance = TaskApiService._internal();
  TaskApiService._internal();

  static const String baseUrl = 'https://share.tryapi.store';
  static const String tasksEndpoint = '/mock/teach/tasks';
  static const String mockBearerToken = 'MOCK_API_TOKEN';

  final TaskService _taskService = TaskService();

  Map<String, String> get defaultHeaders => {
        'Content-Type': 'application/json; charset=utf-8',
        'Authorization': 'Bearer $mockBearerToken',
      };

  /// [GET /mock/teach/tasks]
  /// Tải toàn bộ danh sách công việc (hỗ trợ lọc theo category và từ khóa query)
  Future<List<TaskModel>> getTasks({
    String userId = 'guest_user',
    String? category,
    String? query,
  }) async {
    debugPrint('API Request: GET $baseUrl$tasksEndpoint');
    final tasks = await _taskService.getTasksStream(userId).first;

    return tasks.where((t) {
      final matchCat = category == null ||
          category.isEmpty ||
          category == 'Tất cả' ||
          t.category == category;
      final matchQuery = query == null ||
          query.isEmpty ||
          t.title.toLowerCase().contains(query.toLowerCase()) ||
          t.note.toLowerCase().contains(query.toLowerCase());
      return matchCat && matchQuery;
    }).toList();
  }

  /// [GET /mock/teach/tasks/{id}]
  /// Lấy chi tiết một công việc theo ID khi người dùng bấm vào
  Future<TaskModel?> getTaskById(String id) async {
    debugPrint('API Request: GET $baseUrl$tasksEndpoint/$id');
    return await _taskService.getTaskStream(id).first;
  }

  /// [POST /mock/teach/tasks]
  /// Thêm mới một công việc
  Future<void> createTask(TaskModel task) async {
    debugPrint('API Request: POST $baseUrl$tasksEndpoint - Body: ${jsonEncode(_toJsonApiMap(task))}');
    await _taskService.addTask(
      title: task.title,
      note: task.note,
      category: task.category,
      dateLabel: task.dateLabel,
      time: task.time,
      priority: task.priority,
      remind: task.remind,
      remindText: task.remindText,
      subtasks: task.subtasks,
      dueDate: task.dueDate,
      userId: task.userId,
    );
  }

  /// [PATCH /mock/teach/tasks/{id}]
  /// Cập nhật công việc hoặc đổi trạng thái hoàn thành
  Future<void> patchTask(TaskModel updatedTask) async {
    debugPrint(
        'API Request: PATCH $baseUrl$tasksEndpoint/${updatedTask.id} - Body: ${jsonEncode(_toJsonApiMap(updatedTask))}');
    await _taskService.updateTask(updatedTask);
  }

  /// [DELETE /mock/teach/tasks/{id}]
  /// Xóa công việc theo ID
  Future<void> deleteTask(String id) async {
    debugPrint('API Request: DELETE $baseUrl$tasksEndpoint/$id');
    await _taskService.deleteTask(id);
  }

  /// Chuyển đổi sang đúng cấu trúc JSON mẫu trong slide bài tập
  Map<String, dynamic> _toJsonApiMap(TaskModel task) {
    return {
      'id': task.id,
      'title': task.title,
      'note': task.note,
      'category': task.category == 'Học tập' ? 'study' : 'life',
      'date': '2026-10-20',
      'time': task.time,
      'priority': task.priority,
      'remind': task.remind,
      'done': task.isCompleted,
      'subtasks': task.subtasks.map((s) => s.toMap()).toList(),
    };
  }
}

