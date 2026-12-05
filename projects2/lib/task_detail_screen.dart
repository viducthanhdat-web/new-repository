import 'package:flutter/material.dart';
import 'models/task_model.dart';
import 'services/task_service.dart';
import 'widgets/task_form_sheet.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel initialTask;
  final String backLabel;

  const TaskDetailScreen({
    super.key,
    required this.initialTask,
    this.backLabel = 'Trang chủ',
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final TaskService _taskService = TaskService();
  final TextEditingController _subtaskController = TextEditingController();

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  String _priorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Ưu tiên cao';
      case 'low':
        return 'Ưu tiên thấp';
      default:
        return 'Ưu tiên vừa';
    }
  }

  Color _priorityBgColor(String priority) {
    switch (priority) {
      case 'high':
        return const Color(0xFFFFEFE5);
      case 'low':
        return const Color(0xFFE8F5E9);
      default:
        return const Color(0xFFFFF8E1);
    }
  }

  Color _priorityTextColor(String priority) {
    switch (priority) {
      case 'high':
        return const Color(0xFFD84315);
      case 'low':
        return const Color(0xFF2E7D32);
      default:
        return const Color(0xFFF57F17);
    }
  }

  void _showEditSubtaskDialog(TaskModel task, SubTask subtask) {
    final editController = TextEditingController(text: subtask.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sửa việc nhỏ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: editController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Nhập nội dung việc nhỏ...',
            filled: true,
            fillColor: const Color(0xFFF5F7FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4561E9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final text = editController.text.trim();
              if (text.isNotEmpty) {
                await _taskService.editSubTask(task, subtask.id, text);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TaskModel?>(
      stream: _taskService.getTaskStream(widget.initialTask.id),
      initialData: widget.initialTask,
      builder: (context, snapshot) {
        final task = snapshot.data;
        if (task == null) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: Text('Công việc đã bị xóa')),
          );
        }

        final completedSubtasks = task.subtasks.where((s) => s.isCompleted).length;
        final totalSubtasks = task.subtasks.length;
        final subtaskProgress = totalSubtasks > 0 ? (completedSubtasks / totalSubtasks) : 0.0;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                // Top Navigation Bar: < Trang chủ ... Sửa
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.chevron_left,
                                color: Color(0xFF4561E9),
                                size: 22,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                widget.backLabel,
                                style: const TextStyle(
                                  color: Color(0xFF4561E9),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => showTaskFormSheet(context, existingTask: task),
                        child: const Text(
                          'Sửa',
                          style: TextStyle(
                            color: Color(0xFF4561E9),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hàng Badges: Danh mục + Độ ưu tiên
                        Row(
                          children: [
                            CategoryBadge(category: task.category, isLarge: true),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: _priorityBgColor(task.priority),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _priorityLabel(task.priority),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _priorityTextColor(task.priority),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Tiêu đề công việc
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: task.isCompleted ? Colors.grey : const Color(0xFF1A1D26),
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            height: 1.3,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Khung Hạn chót & Nhắc nhở
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEAECF2)),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey[600]),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Hạn chót',
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${task.dateLabel}, ${task.time}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1D26),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, thickness: 1, color: Color(0xFFEAECF2)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.notifications_none_outlined, size: 19, color: Colors.grey[600]),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Nhắc nhở',
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      task.remind ? task.remindText : 'Tắt',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1D26),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Phần Ghi chú
                        Text(
                          'Ghi chú',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEAECF2)),
                          ),
                          child: Text(
                            task.note.isNotEmpty
                                ? task.note
                                : 'Chưa có ghi chú. Bấm "Sửa" ở góc trên để thêm ghi chú.',
                            style: TextStyle(
                              fontSize: 14,
                              color: task.note.isNotEmpty ? const Color(0xFF2D3142) : Colors.grey[500],
                              height: 1.4,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Phần Việc nhỏ (Subtasks)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Việc nhỏ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '$completedSubtasks/$totalSubtasks',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Thanh tiến độ Việc nhỏ
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: subtaskProgress,
                            minHeight: 5,
                            backgroundColor: const Color(0xFFE5E9F2),
                            color: const Color(0xFF4561E9),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Danh sách các Việc nhỏ
                        ...task.subtasks.map((sub) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFEAECF2)),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => _taskService.toggleSubTask(task, sub.id),
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: sub.isCompleted ? const Color(0xFF4561E9) : Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: sub.isCompleted
                                            ? const Color(0xFF4561E9)
                                            : Colors.grey.shade400,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: sub.isCompleted
                                        ? const Icon(Icons.check, size: 15, color: Colors.white)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _taskService.toggleSubTask(task, sub.id),
                                    child: Text(
                                      sub.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: sub.isCompleted ? Colors.grey[500] : const Color(0xFF1A1D26),
                                        decoration: sub.isCompleted ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  icon: Icon(Icons.edit_outlined, size: 18, color: Colors.grey[500]),
                                  onPressed: () => _showEditSubtaskDialog(task, sub),
                                ),
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFE57373)),
                                  onPressed: () => _taskService.deleteSubTask(task, sub.id),
                                ),
                              ],
                            ),
                          );
                        }),

                        // Ô nhập Thêm việc nhỏ
                        Container(
                          margin: const EdgeInsets.only(top: 4, bottom: 24),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFEAECF2)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.add, size: 20, color: Colors.grey[500]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _subtaskController,
                                  style: const TextStyle(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: 'Thêm việc nhỏ',
                                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  onSubmitted: (value) async {
                                    if (value.trim().isNotEmpty) {
                                      await _taskService.addSubTask(task, value);
                                      _subtaskController.clear();
                                    }
                                  },
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final text = _subtaskController.text.trim();
                                  if (text.isNotEmpty) {
                                    await _taskService.addSubTask(task, text);
                                    _subtaskController.clear();
                                  }
                                },
                                child: const Text(
                                  'Thêm',
                                  style: TextStyle(
                                    color: Color(0xFF4561E9),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Buttons: Đánh dấu hoàn thành & Xóa công việc
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4561E9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            await _taskService.toggleTaskStatus(task.id, task.isCompleted);
                          },
                          child: Text(
                            task.isCompleted ? 'Đánh dấu chưa xong' : 'Đánh dấu hoàn thành',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () async {
                          await _taskService.deleteTask(task.id);
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          'Xóa công việc',
                          style: TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
