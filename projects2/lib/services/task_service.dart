import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import 'firebase_service.dart';

class TaskService {
  static final TaskService _instance = TaskService._internal();
  factory TaskService() => _instance;
  TaskService._internal();

  final CollectionReference _tasksRef =
      FirebaseFirestore.instance.collection('tasks');

  // Bộ nhớ đệm local theo từng userId giúp UI phản hồi tức thì (Optimistic UI)
  // và vẫn hoạt động 100% khi dùng thử (Guest) hoặc khi chưa cấu hình Firestore Rules
  final List<TaskModel> _localTasks = [];
  final StreamController<List<TaskModel>> _localController =
      StreamController<List<TaskModel>>.broadcast();
  String? _seededForUserId;
  bool _hasCompletedInitialSeed = false;

  String _resolveUserId(String userId) {
    if (userId.isNotEmpty) return userId;
    return _seededForUserId ?? 'guest_user';
  }

  void _ensureLocalSeeded(String effectiveUserId) {
    if (_seededForUserId != effectiveUserId) {
      _seededForUserId = effectiveUserId;
      _hasCompletedInitialSeed = false;
      _localTasks
        ..clear()
        ..addAll(_buildSampleTasks(effectiveUserId));
      _notifyLocal();
    }
  }

  void _notifyLocal() {
    if (!_localController.isClosed) {
      _localController.add(List<TaskModel>.unmodifiable(_localTasks));
    }
  }

  // Tạo 6 công việc mẫu với ID riêng theo từng userId để không ghi đè dữ liệu giữa các tài khoản trên Firestore
  List<TaskModel> _buildSampleTasks(String userId) {
    final now = DateTime.now();
    return [
      TaskModel(
        id: '${userId}_task_1',
        title: 'Tập thể dục 30 phút',
        note: 'Chạy bộ nhẹ nhàng và giãn cơ buổi sáng.',
        category: 'Cuộc sống',
        dateLabel: 'Hôm nay',
        time: '06:30',
        priority: 'medium',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: true,
        subtasks: [],
        createdAt: now.subtract(const Duration(minutes: 60)),
        userId: userId,
      ),
      TaskModel(
        id: '${userId}_task_2',
        title: 'Nộp bài tập Lập trình di động',
        note: 'Nộp file .zip lên hệ thống của trường, nhớ kèm ảnh chụp màn hình app.',
        category: 'Học tập',
        dateLabel: 'Hôm nay',
        time: '09:00',
        priority: 'high',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: true,
        subtasks: [
          SubTask(id: '1', title: 'Hoàn thành màn hình Đăng nhập', isCompleted: true),
          SubTask(id: '2', title: 'Chụp ảnh màn hình app', isCompleted: true),
          SubTask(id: '3', title: 'Nén file và nộp bài', isCompleted: false),
        ],
        createdAt: now.subtract(const Duration(minutes: 50)),
        userId: userId,
      ),
      TaskModel(
        id: '${userId}_task_3',
        title: 'Ôn chương 3 – Cấu trúc dữ liệu',
        note: 'Tập trung phần cây nhị phân và bảng băm.',
        category: 'Học tập',
        dateLabel: 'Hôm nay',
        time: '14:00',
        priority: 'high',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: false,
        subtasks: [
          SubTask(id: '1', title: 'Đọc lại slide bài giảng', isCompleted: true),
          SubTask(id: '2', title: 'Làm 10 bài tập cuối chương', isCompleted: false),
        ],
        createdAt: now.subtract(const Duration(minutes: 40)),
        userId: userId,
      ),
      TaskModel(
        id: '${userId}_task_4',
        title: 'Đi chợ mua đồ cho tuần',
        note: 'Mua rau xanh, ức gà, trứng và trái cây.',
        category: 'Cuộc sống',
        dateLabel: 'Hôm nay',
        time: '17:30',
        priority: 'medium',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: false,
        subtasks: [],
        createdAt: now.subtract(const Duration(minutes: 30)),
        userId: userId,
      ),
      TaskModel(
        id: '${userId}_task_5',
        title: 'Gọi điện về nhà',
        note: 'Hỏi thăm sức khỏe bố mẹ cuối tuần.',
        category: 'Cuộc sống',
        dateLabel: 'Ngày mai',
        time: '20:00',
        priority: 'low',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: false,
        subtasks: [],
        createdAt: now.subtract(const Duration(minutes: 20)),
        userId: userId,
      ),
      TaskModel(
        id: '${userId}_task_6',
        title: 'Họp nhóm đồ án',
        note: 'Thống nhất phân công nhiệm vụ Tuần 4 và kiểm tra tiến độ.',
        category: 'Học tập',
        dateLabel: 'Tuần sau',
        time: '09:00',
        priority: 'high',
        remind: true,
        remindText: 'Trước 15 phút',
        isCompleted: false,
        subtasks: [],
        createdAt: now.subtract(const Duration(minutes: 10)),
        userId: userId,
      ),
    ];
  }

  // Lấy stream danh sách task thời gian thực (Đồng bộ cả Local + Cloud Firestore)
  Stream<List<TaskModel>> getTasksStream(String userId) {
    final effectiveUserId = _resolveUserId(userId);
    _ensureLocalSeeded(effectiveUserId);

    late StreamController<List<TaskModel>> controller;
    StreamSubscription? firestoreSub;
    StreamSubscription? localSub;

    controller = StreamController<List<TaskModel>>.broadcast(
      onListen: () {
        // Phát ngay dữ liệu hiện có để UI hiển thị tức thì
        controller.add(List<TaskModel>.unmodifiable(_localTasks));

        localSub = _localController.stream.listen((tasks) {
          if (!controller.isClosed) {
            controller.add(tasks);
          }
        });

        firestoreSub = _tasksRef
            .where('userId', isEqualTo: effectiveUserId)
            .snapshots()
            .listen(
          (snapshot) {
            if (snapshot.docs.isNotEmpty || _hasCompletedInitialSeed) {
              final list = snapshot.docs
                  .map((doc) => TaskModel.fromFirestore(doc))
                  .toList();
              list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
              _localTasks
                ..clear()
                ..addAll(list);
              if (!controller.isClosed) {
                controller.add(List<TaskModel>.unmodifiable(_localTasks));
              }
            }
          },
          onError: (e) {
            debugPrint('Firestore stream fallback to local: $e');
          },
        );
      },
      onCancel: () {
        firestoreSub?.cancel();
        localSub?.cancel();
      },
    );

    return controller.stream;
  }

  // Lấy stream chi tiết 1 công việc theo taskId (GET /tasks/{id})
  Stream<TaskModel?> getTaskStream(String taskId) {
    return getTasksStream(_seededForUserId ?? '').map((tasks) {
      try {
        return tasks.firstWhere((t) => t.id == taskId);
      } catch (_) {
        return null;
      }
    });
  }

  // Thêm công việc mới
  Future<void> addTask({
    required String title,
    required String category,
    required String userId,
    String note = '',
    String dateLabel = 'Hôm nay',
    String time = '09:00',
    String priority = 'medium',
    bool remind = true,
    String remindText = 'Trước 15 phút',
    List<SubTask> subtasks = const [],
    DateTime? dueDate,
  }) async {
    final effectiveUserId = _resolveUserId(userId);
    final docRef = _tasksRef.doc();
    final newTask = TaskModel(
      id: docRef.id,
      title: title,
      note: note,
      category: category,
      dateLabel: dateLabel,
      time: time,
      priority: priority,
      remind: remind,
      remindText: remindText,
      isCompleted: false,
      subtasks: subtasks,
      dueDate: dueDate,
      createdAt: DateTime.now(),
      userId: effectiveUserId,
    );

    _localTasks.add(newTask);
    _notifyLocal();

    try {
      await docRef.set(newTask.toMap());
      await AppFirebaseService.instance.logTaskCreated(category);
    } catch (e) {
      debugPrint('Lưu local thành công (Firestore: $e)');
    }
  }

  // Cập nhật thông tin công việc (PATCH /tasks/{id})
  Future<void> updateTask(TaskModel task) async {
    final idx = _localTasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _localTasks[idx] = task;
      _notifyLocal();
    }

    try {
      await _tasksRef.doc(task.id).set(task.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Cập nhật local thành công (Firestore: $e)');
    }
  }

  // Chuyển đổi trạng thái hoàn thành (Toggle)
  Future<void> toggleTaskStatus(String taskId, bool currentStatus) async {
    final newStatus = !currentStatus;
    TaskModel? updatedTask;

    final idx = _localTasks.indexWhere((t) => t.id == taskId);
    if (idx != -1) {
      updatedTask = _localTasks[idx].copyWith(isCompleted: newStatus);
      _localTasks[idx] = updatedTask;
      _notifyLocal();
    }

    try {
      if (updatedTask != null) {
        await _tasksRef
            .doc(taskId)
            .set(updatedTask.toMap(), SetOptions(merge: true));
      } else {
        await _tasksRef.doc(taskId).set(
          {'isCompleted': newStatus, 'done': newStatus},
          SetOptions(merge: true),
        );
      }
      if (newStatus) {
        await AppFirebaseService.instance.logTaskCompleted(taskId);
      }
    } catch (e) {
      debugPrint('Toggle local thành công (Firestore: $e)');
    }
  }

  // Xóa công việc (DELETE /tasks/{id})
  Future<void> deleteTask(String taskId) async {
    _localTasks.removeWhere((t) => t.id == taskId);
    _notifyLocal();

    try {
      await _tasksRef.doc(taskId).delete();
    } catch (e) {
      debugPrint('Xóa local thành công (Firestore: $e)');
    }
  }

  // --- Quản lý Việc nhỏ (Subtasks) ---
  Future<void> addSubTask(TaskModel task, String subTaskTitle) async {
    if (subTaskTitle.trim().isEmpty) return;
    final newSubTask = SubTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: subTaskTitle.trim(),
      isCompleted: false,
    );
    final updatedSubtasks = [...task.subtasks, newSubTask];
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> toggleSubTask(TaskModel task, String subTaskId) async {
    final updatedSubtasks = task.subtasks.map((s) {
      if (s.id == subTaskId) {
        return s.copyWith(isCompleted: !s.isCompleted);
      }
      return s;
    }).toList();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> editSubTask(
      TaskModel task, String subTaskId, String newTitle) async {
    if (newTitle.trim().isEmpty) return;
    final updatedSubtasks = task.subtasks.map((s) {
      if (s.id == subTaskId) {
        return s.copyWith(title: newTitle.trim());
      }
      return s;
    }).toList();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> deleteSubTask(TaskModel task, String subTaskId) async {
    final updatedSubtasks =
        task.subtasks.where((s) => s.id != subTaskId).toList();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  // Khởi tạo / Đặt lại dữ liệu mẫu giống 100% thiết kế bài tập UTH SmartTasks
  Future<void> resetToSampleTasks(String userId) async {
    final effectiveUserId = _resolveUserId(userId);
    final samples = _buildSampleTasks(effectiveUserId);

    _seededForUserId = effectiveUserId;
    _localTasks
      ..clear()
      ..addAll(samples);
    _notifyLocal();

    try {
      final existing =
          await _tasksRef.where('userId', isEqualTo: effectiveUserId).get();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in existing.docs) {
        batch.delete(doc.reference);
      }
      for (final task in samples) {
        final ref = _tasksRef.doc(task.id);
        batch.set(ref, task.toMap());
      }
      await batch.commit();
      _hasCompletedInitialSeed = true;
    } catch (e) {
      debugPrint('Khôi phục dữ liệu mẫu local (Firestore: $e)');
    }
  }

  // Tự động tạo dữ liệu mẫu nếu tài khoản mới chưa có công việc nào trên Firestore
  Future<void> seedSampleTasksIfEmpty(String userId) async {
    final effectiveUserId = _resolveUserId(userId);
    _ensureLocalSeeded(effectiveUserId);

    try {
      final snap = await _tasksRef
          .where('userId', isEqualTo: effectiveUserId)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) {
        await resetToSampleTasks(effectiveUserId);
      } else {
        _hasCompletedInitialSeed = true;
      }
    } catch (e) {
      debugPrint('Seed sample tasks fallback to local: $e');
    }
  }
}
