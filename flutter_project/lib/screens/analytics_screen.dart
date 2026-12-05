import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/models.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  String _formatVND(double amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final income = provider.totalIncome;
    final expense = provider.totalExpense;
    final balance = provider.balance;
    final transactions = provider.transactions;
    final categories = provider.categories;

    // Calculate spending per category
    final Map<String, double> categorySpending = {};
    for (var tx in transactions.where((t) => t.type == TransactionType.expense)) {
      categorySpending[tx.categoryId] = (categorySpending[tx.categoryId] ?? 0) + tx.amount;
    }

    final sortedCategories = categories.where((c) => (categorySpending[c.id] ?? 0) > 0).toList()
      ..sort((a, b) => (categorySpending[b.id] ?? 0).compareTo(categorySpending[a.id] ?? 0));

    final savingsRate = income > 0 ? (((income - expense) / income) * 100).clamp(0, 100) : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Báo cáo & Phân tích', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricItem(label: 'Tổng thu', amount: income, color: const Color(0xFF16A34A), isPlus: true),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildMetricItem(label: 'Tổng chi', amount: expense, color: const Color(0xFFDC2626), isPlus: false),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildMetricItem(label: 'Số dư ròng', amount: balance, color: const Color(0xFF223B20), isPlus: false),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tỷ lệ tiết kiệm / Tích lũy:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      Text('${savingsRate.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF223B20))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Chi tiêu theo danh mục', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 12),

            if (sortedCategories.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Center(
                  child: Text('Chưa có chi tiêu nào được ghi nhận.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ),
              )
            else
              ...sortedCategories.map((cat) {
                final spent = categorySpending[cat.id] ?? 0;
                final pct = expense > 0 ? (spent / expense) * 100 : 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                          Text('${_formatVND(spent)} (${pct.toStringAsFixed(1)}%)',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E293B))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (pct / 100.0).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade100,
                          valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({required String label, required double amount, required Color color, required bool isPlus}) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            '${isPlus ? "+" : ""}${NumberFormat.compactCurrency(locale: "vi_VN", symbol: "₫").format(amount)}',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
