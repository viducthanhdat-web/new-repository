import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/models.dart';

class AddEntryScreen extends StatefulWidget {
  final bool initialIsIncome;
  const AddEntryScreen({super.key, this.initialIsIncome = false});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  late bool _isIncome;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _isIncome = widget.initialIsIncome;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amountText = _amountController.text.replaceAll('.', '').replaceAll(',', '').trim();
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ lớn hơn 0')),
      );
      return;
    }

    final provider = context.read<ExpenseProvider>();

    if (_isIncome) {
      provider.addIncome(
        amount: amount,
        note: _noteController.text.trim().isEmpty ? 'Thu nhập' : _noteController.text.trim(),
      );
    } else {
      final categoryId = _selectedCategoryId ?? (provider.categories.isNotEmpty ? provider.categories.first.id : 'other');
      final cat = provider.categories.firstWhere(
        (c) => c.id == categoryId,
        orElse: () => ExpenseCategory(
          id: categoryId,
          name: 'Chi tiêu',
          iconName: 'category',
          color: Colors.teal,
          description: '',
        ),
      );

      provider.addExpense(
        categoryId: categoryId,
        categoryName: cat.name,
        amount: amount,
        note: _noteController.text.trim(),
        date: _selectedDate,
      );
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã lưu thành công: ${_isIncome ? "+ " : "- "}${NumberFormat.currency(locale: "vi_VN", symbol: "₫", decimalDigits: 0).format(amount)}'),
        backgroundColor: const Color(0xFF223B20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final categories = provider.categories;

    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Segmented switch Income / Expense
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isIncome = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_isIncome ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: !_isIncome
                              ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Chi tiêu (-)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: !_isIncome ? const Color(0xFFDC2626) : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isIncome = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _isIncome ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: _isIncome
                              ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Thu nhập (+)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isIncome ? const Color(0xFF16A34A) : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Amount Input
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF223B20)),
              decoration: InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                hintText: '0',
                suffixText: '₫',
                suffixStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF223B20)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
            // Category selector (if expense)
            if (!_isIncome) ...[
              const Text('Danh mục', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
              const SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final cat = categories[i];
                    final isSel = _selectedCategoryId == cat.id;
                    return ChoiceChip(
                      label: Text(cat.name),
                      selected: isSel,
                      selectedColor: const Color(0xFF223B20),
                      labelStyle: TextStyle(
                        color: isSel ? const Color(0xFFD6E6B8) : Colors.black87,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _selectedCategoryId = cat.id);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Note
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Ghi chú (Ví dụ: Ăn trưa phở bò, xăng xe...)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 24),
            // Submit Button
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF223B20),
                foregroundColor: const Color(0xFFD6E6B8),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Lưu giao dịch', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
