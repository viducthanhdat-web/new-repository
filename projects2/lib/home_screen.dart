import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'models/task_model.dart';
import 'profile_screen.dart';
import 'services/firebase_service.dart';
import 'services/task_service.dart';
import 'task_detail_screen.dart';
import 'widgets/task_form_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskService _taskService = TaskService();
  final TextEditingController _searchController = TextEditingController();

  int _currentTabIndex = 0; // 0: Trang chủ, 1: Danh sách, 3: Thông báo, 4: Cài đặt
  String _selectedCategory = 'Tất cả'; // 'Tất cả', 'Học tập', 'Cuộc sống'
  String _searchQuery = '';
  bool _isSeeding = false;
  StreamSubscription<RemoteMessage>? _fcmSubscription;

  @override
  void initState() {
    super.initState();
    _initSampleData();
    // Lắng nghe thông báo đẩy từ Firebase gửi về Client khi đang mở app
    _fcmSubscription = AppFirebaseService.instance.onMessageStream.listen((message) {
      if (!mounted) return;
      setState(() {});
      final title = message.notification?.title ?? 'Thông báo từ UTH Todo';
      final body = message.notification?.body ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF4561E9),
          content: Text(body.isNotEmpty ? '$title: $body' : title),
        ),
      );
    });
  }

  Future<void> _initSampleData() async {
    final user = FirebaseAuth.instance.currentUser;
    await _taskService.seedSampleTasksIfEmpty(user?.uid ?? 'guest_user');
  }

  @override
  void dispose() {
    _fcmSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _getVietnameseDateString() {
    final now = DateTime.now();
    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final weekday = weekdays[now.weekday - 1];
    return '$weekday, ${now.day} tháng ${now.month}';
  }

  void _openTaskDetail(TaskModel task, String backLabel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(
          initialTask: task,
          backLabel: backLabel,
        ),
      ),
    );
  }

  // Widget dùng chung cho 2 thẻ thống kê Danh mục (Học tập / Cuộc sống)
  Widget _buildCategoryStatCard({
    required String category,
    required int remainingCount,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() {
            _selectedCategory = category;
            _currentTabIndex = 1;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAECF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D26),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$remainingCount việc còn lại',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget dùng chung cho thẻ công việc ở cả màn Trang chủ và màn Danh sách
  Widget _buildTaskCard(TaskModel task, {required bool isHomeTab}) {
    final isUrgent = !isHomeTab && task.priority == 'high' && !task.isCompleted;
    final compactCompletedInList = !isHomeTab && task.isCompleted;
    final timeText = isHomeTab ? task.time : '${task.dateLabel}, ${task.time}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAECF2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openTaskDetail(task, isHomeTab ? 'Trang chủ' : 'Danh sách'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _taskService.toggleTaskStatus(task.id, task.isCompleted),
                child: Icon(
                  task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: task.isCompleted ? const Color(0xFF4561E9) : Colors.grey[400],
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: compactCompletedInList
                    ? Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey[400],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: task.isCompleted ? Colors.grey[400] : const Color(0xFF1A1D26),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              CategoryBadge(category: task.category),
                              const SizedBox(width: 8),
                              Text(
                                timeText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              if (isHomeTab)
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 20)
              else if (isUrgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Gấp',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE53935),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== FLOW 1: MÀN HÌNH TRANG CHỦ (IMAGE 1) ====================
  Widget _buildHomeTab(List<TaskModel> allTasks, String initials, String displayName, String userId) {
    final todayTasks = allTasks.where((t) => t.dateLabel == 'Hôm nay').toList();
    final tasksForProgress = todayTasks.isNotEmpty ? todayTasks : allTasks;

    final completedTodayCount = tasksForProgress.where((t) => t.isCompleted).length;
    final totalTodayCount = tasksForProgress.length;
    final double progress = totalTodayCount > 0 ? (completedTodayCount / totalTodayCount) : 0.0;

    final studyRemainingCount =
        allTasks.where((t) => t.category == 'Học tập' && !t.isCompleted).length;
    final lifeRemainingCount =
        allTasks.where((t) => t.category == 'Cuộc sống' && !t.isCompleted).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Avatar + Ngày tháng / Chào bạn! + Chuông thông báo có chấm đỏ
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFE8EEFF),
                  foregroundColor: const Color(0xFF4561E9),
                  child: Text(
                    initials,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getVietnameseDateString(),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName == 'Khách' || displayName.isEmpty
                          ? 'Chào bạn!'
                          : 'Chào $displayName!',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1D26),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() => _currentTabIndex = 3);
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEAECF2)),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.notifications_none, color: Color(0xFF1A1D26), size: 22),
                      Positioned(
                        top: 9,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE53935),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 2. Thẻ Tiến độ hôm nay (Progress Card màu xanh)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4561E9), Color(0xFF3951D6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4561E9).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tiến độ hôm nay',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$completedTodayCount/$totalTodayCount việc',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        totalTodayCount == 0
                            ? 'Chưa có việc nào hôm nay'
                            : progress == 1.0
                                ? 'Tuyệt vời! Đã hoàn thành tất cả!'
                                : progress >= 0.5
                                    ? 'Đã hơn nửa chặng, cố lên!'
                                    : 'Bắt đầu ngày mới đầy năng lượng!',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 62,
                      height: 62,
                      child: CircularProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white24,
                        color: Colors.white,
                        strokeWidth: 6,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. Hai thẻ Thống kê Danh mục: Học tập & Cuộc sống
          Row(
            children: [
              _buildCategoryStatCard(
                category: 'Học tập',
                remainingCount: studyRemainingCount,
                icon: Icons.school_outlined,
                iconBgColor: const Color(0xFFE8EEFF),
                iconColor: const Color(0xFF4561E9),
              ),
              const SizedBox(width: 12),
              _buildCategoryStatCard(
                category: 'Cuộc sống',
                remainingCount: lifeRemainingCount,
                icon: Icons.coffee_outlined,
                iconBgColor: const Color(0xFFFFF3E0),
                iconColor: const Color(0xFFE65100),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 4. Header: Việc hôm nay ... Xem tất cả
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Việc hôm nay',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D26),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = 'Tất cả';
                    _currentTabIndex = 1;
                  });
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Xem tất cả',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4561E9),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 5. Danh sách Việc hôm nay
          if (tasksForProgress.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEAECF2)),
              ),
              child: Column(
                children: [
                  Icon(Icons.task_alt, size: 48, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text(
                    'Chưa có công việc nào hôm nay.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isSeeding
                        ? null
                        : () async {
                            setState(() => _isSeeding = true);
                            await _taskService.resetToSampleTasks(userId);
                            if (mounted) setState(() => _isSeeding = false);
                          },
                    icon: const Icon(Icons.restore, size: 18),
                    label: const Text('Tải dữ liệu mẫu bài tập'),
                  ),
                ],
              ),
            )
          else
            ...tasksForProgress.map((task) => _buildTaskCard(task, isHomeTab: true)),
        ],
      ),
    );
  }

  // ==================== FLOW 2: MÀN HÌNH DANH SÁCH (IMAGE 2) ====================
  Widget _buildTaskListTab(List<TaskModel> allTasks) {
    final incompleteTotalCount = allTasks.where((t) => !t.isCompleted).length;

    final filtered = allTasks.where((t) {
      final matchesCategory =
          _selectedCategory == 'Tất cả' || t.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.note.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    final todoTasks = filtered.where((t) => !t.isCompleted).toList();
    final doneTasks = filtered.where((t) => t.isCompleted).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Header: Danh sách ... 4 việc chưa xong
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                'Danh sách',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D26),
                ),
              ),
              Text(
                '$incompleteTotalCount việc chưa xong',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // 2. Thanh tìm kiếm: Tìm công việc
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Tìm công việc',
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.grey[500], size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 3. Hàng Filter Pills: Tất cả | Học tập | Cuộc sống
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: ['Tất cả', 'Học tập', 'Cuộc sống'].map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedCategory = category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1A1D26) : const Color(0xFFF0F2F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        // 4. Danh sách phân nhóm: CẦN LÀM & ĐÃ XONG
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'Không tìm thấy công việc phù hợp.',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  children: [
                    if (todoTasks.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Text(
                          'CẦN LÀM',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      ...todoTasks.map((task) => _buildTaskCard(task, isHomeTab: false)),
                    ],
                    if (doneTasks.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                        child: Text(
                          'ĐÃ XONG',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      ...doneTasks.map((task) => _buildTaskCard(task, isHomeTab: false)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  // ==================== TAB 3: THÔNG BÁO (FCM CLIENT + LỜI NHẮC VIỆC) ====================
  Widget _buildNotificationsTab(List<TaskModel> allTasks) {
    final remindTasks = allTasks.where((t) => !t.isCompleted && t.remind).toList();
    final fcmService = AppFirebaseService.instance;
    final isAuthorized =
        fcmService.notificationStatus == AuthorizationStatus.authorized ||
            fcmService.notificationStatus == AuthorizationStatus.provisional;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông báo',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1D26)),
          ),
          const SizedBox(height: 12),

          // Thẻ trạng thái kết nối Firebase Cloud Messaging (Xin quyền thông báo về Client)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isAuthorized ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isAuthorized ? Colors.green.shade200 : Colors.orange.shade200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isAuthorized ? Icons.verified_outlined : Icons.notifications_off_outlined,
                  color: isAuthorized ? Colors.green[700] : Colors.orange[800],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAuthorized
                            ? 'Firebase FCM: Đã cấp quyền nhận thông báo'
                            : 'Chưa cấp quyền thông báo đẩy (FCM)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isAuthorized ? Colors.green[800] : Colors.orange[900],
                        ),
                      ),
                      if (fcmService.fcmToken != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Token: ${fcmService.fcmToken!.substring(0, 18)}...',
                          style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                        ),
                      ],
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final status = await fcmService.requestNotificationPermission();
                    if (!mounted) return;
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          status == AuthorizationStatus.authorized
                              ? 'Đã cấp quyền thông báo về Client thành công!'
                              : 'Trạng thái quyền thông báo: ${status.name}',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    isAuthorized ? 'Làm mới' : 'Xin quyền',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Expanded(
            child: (remindTasks.isEmpty && fcmService.receivedMessages.isEmpty)
                ? Center(
                    child: Text(
                      'Không có lời nhắc nào sắp tới.',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  )
                : ListView(
                    children: [
                      if (fcmService.receivedMessages.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'THÔNG BÁO TỪ FIREBASE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        ...fcmService.receivedMessages.map((msg) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFEAECF2)),
                            ),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.campaign_outlined, color: Color(0xFFE65100)),
                              ),
                              title: Text(
                                msg.notification?.title ?? 'Thông báo hệ thống',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: Text(
                                msg.notification?.body ?? '',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                      ],
                      if (remindTasks.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'NHẮC NHỞ CÔNG VIỆC',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        ...remindTasks.map((task) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFEAECF2)),
                            ),
                            child: ListTile(
                              onTap: () => _openTaskDetail(task, 'Thông báo'),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8EEFF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.notifications_active_outlined, color: Color(0xFF4561E9)),
                              ),
                              title: Text(
                                task.title,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: Text(
                                'Hạn chót: ${task.dateLabel}, ${task.time} • Nhắc ${task.remindText.toLowerCase()}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                              trailing: const Icon(Icons.chevron_right, size: 20),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 4: CÀI ĐẶT & ĐẶT LẠI DỮ LIỆU MẪU ====================
  Widget _buildSettingsTab(String userId) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cài đặt',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1D26)),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAECF2)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: Color(0xFF4561E9)),
                  title: const Text('Hồ sơ người dùng', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Xem thông tin tài khoản và đăng xuất'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfileScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore, color: Colors.orange),
                  title: const Text('Đặt lại dữ liệu mẫu', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Khôi phục 6 công việc mẫu giống chuẩn bài tập Tuần 4'),
                  trailing: _isSeeding
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _isSeeding
                      ? null
                      : () async {
                          setState(() => _isSeeding = true);
                          await _taskService.resetToSampleTasks(userId);
                          if (mounted) {
                            setState(() {
                              _isSeeding = false;
                              _currentTabIndex = 0;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã khôi phục dữ liệu mẫu thành công!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? '';
    final displayName = user?.displayName ?? 'Khách';
    final initials = getUserInitials(displayName, fallback: 'K');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: StreamBuilder<List<TaskModel>>(
          stream: _taskService.getTasksStream(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4561E9)),
              );
            }

            final allTasks = snapshot.data ?? [];

            switch (_currentTabIndex) {
              case 1:
                return _buildTaskListTab(allTasks);
              case 3:
                return _buildNotificationsTab(allTasks);
              case 4:
                return _buildSettingsTab(userId);
              case 0:
              default:
                return _buildHomeTab(allTasks, initials, displayName, userId);
            }
          },
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEAECF2), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTabIndex,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF4561E9),
          unselectedItemColor: Colors.grey[500],
          selectedFontSize: 11,
          unselectedFontSize: 11,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            if (index == 2) {
              showTaskFormSheet(context, userId: userId);
            } else {
              setState(() => _currentTabIndex = index);
            }
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Trang chủ',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.format_list_bulleted),
              label: 'Danh sách',
            ),
            BottomNavigationBarItem(
              icon: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF4561E9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4561E9).withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 26),
              ),
              label: '',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none),
              activeIcon: Icon(Icons.notifications),
              label: 'Thông báo',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.tune),
              label: 'Cài đặt',
            ),
          ],
        ),
      ),
    );
  }
}
