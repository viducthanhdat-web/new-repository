import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final txCount = provider.transactions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Tài khoản & Thiết lập', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFF223B20),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.person, size: 38, color: Color(0xFFD6E6B8)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Người dùng Save For You', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text('Sổ chi tiêu cá nhân thông minh', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Statistics Overview
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text('$txCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF223B20))),
                    const SizedBox(height: 4),
                    Text('Giao dịch', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
                Container(width: 1, height: 32, color: Colors.grey.shade200),
                Column(
                  children: [
                    Text('${provider.categories.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF223B20))),
                    const SizedBox(height: 4),
                    Text('Danh mục', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
                Container(width: 1, height: 32, color: Colors.grey.shade200),
                Column(
                  children: [
                    Text('${provider.savingsGoals.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF223B20))),
                    const SizedBox(height: 4),
                    Text('Quỹ mục tiêu', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // App Settings Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.attach_money, color: Color(0xFF223B20)),
                  title: const Text('Đơn vị tiền tệ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: const Text('VNĐ (₫)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF223B20))),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Color(0xFF223B20)),
                  title: const Text('Phiên bản ứng dụng', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: const Text('v1.0.0 (Flutter Dart)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Danger zone: Reset Data
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.red.shade100),
            ),
            child: ListTile(
              leading: const Icon(Icons.refresh, color: Colors.red),
              title: const Text('Đặt lại dữ liệu về mặc định', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red)),
              subtitle: const Text('Xóa giao dịch đã ghi, đưa số dư về 0 ₫', style: TextStyle(fontSize: 11)),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Xác nhận đặt lại?'),
                    content: const Text('Tất cả giao dịch sẽ được đưa về mặc định ban đầu.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        onPressed: () {
                          provider.resetToCleanDefault();
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đặt lại dữ liệu về mặc định!')));
                        },
                        child: const Text('Đặt lại'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
