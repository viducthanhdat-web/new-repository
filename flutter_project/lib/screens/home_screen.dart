import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/models.dart';
import 'savings_screen.dart';
import 'add_entry_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String formatVND(double amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final balance = provider.balance;
    final income = provider.totalIncome;
    final expense = provider.totalExpense;
    final emergencyFund = provider.emergencyFund;
    final transactions = provider.transactions;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Sổ Chi Tiêu & Quỹ Tiết Kiệm', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF223B20), Color(0xFF2E4E2C)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TỔNG SỐ DƯ KHẢ DỤNG', style: TextStyle(color: Color(0xFFD6E6B8), fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(formatVND(balance), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Thu nhập: + ${formatVND(income)}', style: const TextStyle(color: Color(0xFF86EFAC), fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('Chi tiêu: - ${formatVND(expense)}', style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF223B20)),
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                    label: const Text('+ Thêm tiền vào', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const AddEntryScreen(initialIsIncome: true));
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF223B20)),
                    icon: const Icon(Icons.shield, color: Colors.amber),
                    label: const Text('Quỹ dự phòng', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Giao dịch (${transactions.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF223B20))),
            const SizedBox(height: 8),
            if (transactions.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('Chưa có giao dịch. Bắt đầu từ 0 ₫.')))
            else
              ...transactions.map((tx) => ListTile(
                title: Text(tx.subcategory ?? tx.categoryName),
                subtitle: Text(tx.note),
                trailing: Text('${tx.type == TransactionType.income ? "+" : "-"}${formatVND(tx.amount)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: tx.type == TransactionType.income ? Colors.green : Colors.red)),
              )),
          ],
        ),
      ),
    );
  }
}