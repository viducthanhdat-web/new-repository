import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

/// Hàm tiện ích lấy chữ cái viết tắt của tên người dùng (dùng chung cho Home & Profile)
String getUserInitials(String? displayName, {String fallback = 'K'}) {
  final trimmed = (displayName ?? '').trim();
  if (trimmed.isEmpty || trimmed == 'Khách' || trimmed == 'Người dùng Ẩn danh') {
    return fallback;
  }
  final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.length > 1) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return parts.first[0].toUpperCase();
}

/// Widget hiển thị nhãn Danh mục ('Học tập' / 'Cuộc sống') dùng chung
class CategoryBadge extends StatelessWidget {
  final String category;
  final bool isLarge;

  const CategoryBadge({
    super.key,
    required this.category,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final isStudy = category == 'Học tập';
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 10 : 8,
        vertical: isLarge ? 5 : 2,
      ),
      decoration: BoxDecoration(
        color: isStudy ? const Color(0xFFE8EEFF) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(isLarge ? 8 : 6),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: isLarge ? 12 : 11,
          fontWeight: FontWeight.w600,
          color: isStudy ? const Color(0xFF4561E9) : const Color(0xFFE65100),
        ),
      ),
    );
  }
}

/// BottomSheet dùng chung cho cả Thêm mới và Chỉnh sửa công việc
Future<void> showTaskFormSheet(
  BuildContext context, {
  String userId = '',
  TaskModel? existingTask,
}) async {
  final isEditing = existingTask != null;
  final taskService = TaskService();

  final titleController = TextEditingController(text: existingTask?.title ?? '');
  final noteController = TextEditingController(text: existingTask?.note ?? '');
  final timeController = TextEditingController(text: existingTask?.time ?? '14:00');

  String selectedCategory = existingTask?.category ?? 'Học tập';
  String selectedDateLabel =
      ['Hôm nay', 'Ngày mai', 'Tuần sau'].contains(existingTask?.dateLabel)
          ? existingTask!.dateLabel
          : 'Hôm nay';
  String selectedPriority = existingTask?.priority ?? 'medium';
  bool remind = existingTask?.remind ?? true;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Chỉnh sửa công việc' : 'Thêm việc mới',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    autofocus: !isEditing,
                    decoration: InputDecoration(
                      hintText: 'Nhập tên công việc...',
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Ghi chú (tùy chọn)...',
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Danh mục:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Học tập', 'Cuộc sống'].map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: (cat == 'Học tập' ? const Color(0xFF4561E9) : Colors.orange)
                              .withValues(alpha: 0.2),
                          onSelected: (val) {
                            if (val) setSheetState(() => selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ngày hạn chót:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: selectedDateLabel,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF5F7FA),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: ['Hôm nay', 'Ngày mai', 'Tuần sau']
                                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setSheetState(() => selectedDateLabel = val);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Giờ:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: timeController,
                              decoration: InputDecoration(
                                hintText: '14:00',
                                filled: true,
                                fillColor: const Color(0xFFF5F7FA),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Độ ưu tiên:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      {'key': 'high', 'label': 'Ưu tiên cao (Gấp)'},
                      {'key': 'medium', 'label': 'Vừa'},
                      {'key': 'low', 'label': 'Thấp'},
                    ].map((item) {
                      final isSelected = selectedPriority == item['key'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(item['label']!),
                          selected: isSelected,
                          selectedColor: const Color(0xFF4561E9).withValues(alpha: 0.2),
                          onSelected: (val) {
                            if (val) setSheetState(() => selectedPriority = item['key']!);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Nhắc nhở (Trước 15 phút)', style: TextStyle(fontSize: 14)),
                    value: remind,
                    activeThumbColor: const Color(0xFF4561E9),
                    onChanged: (val) => setSheetState(() => remind = val),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4561E9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;

                        final formattedTime = timeController.text.trim().isEmpty
                            ? '09:00'
                            : timeController.text.trim();

                        if (isEditing) {
                          await taskService.updateTask(
                            existingTask.copyWith(
                              title: title,
                              note: noteController.text.trim(),
                              category: selectedCategory,
                              dateLabel: selectedDateLabel,
                              time: formattedTime,
                              priority: selectedPriority,
                              remind: remind,
                            ),
                          );
                        } else {
                          await taskService.addTask(
                            title: title,
                            note: noteController.text.trim(),
                            category: selectedCategory,
                            dateLabel: selectedDateLabel,
                            time: formattedTime,
                            priority: selectedPriority,
                            remind: remind,
                            userId: userId,
                          );
                        }

                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(
                        isEditing ? 'Cập nhật' : 'Lưu công việc',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

