import 'package:flutter/material.dart';
import '../models/models.dart';

final List<ExpenseCategory> initialCategories = [
  ExpenseCategory(id: 'food', name: 'Ăn uống', iconName: 'restaurant', color: const Color(0xFFE27D60), description: 'Cơm trưa, ăn sáng, cafe, thực phẩm'),
  ExpenseCategory(id: 'transport', name: 'Đi lại', iconName: 'directions_car', color: const Color(0xFF41B3A3), description: 'Xăng xe, gửi xe, Grab, bảo dưỡng'),
  ExpenseCategory(id: 'shopping', name: 'Mua sắm', iconName: 'shopping_bag', color: const Color(0xFF85DCBA), description: 'Quần áo, đồ dùng cá nhân, siêu thị'),
  ExpenseCategory(id: 'home', name: 'Nhà cửa & Hóa đơn', iconName: 'home', color: const Color(0xFFE8A87C), description: 'Tiền thuê trọ, điện nước, internet'),
  ExpenseCategory(id: 'health', name: 'Y tế & Sức khỏe', iconName: 'local_hospital', color: const Color(0xFFC38D9E), description: 'Thuốc men, khám bệnh, vitamin'),
  ExpenseCategory(id: 'education', name: 'Học tập & Phát triển', iconName: 'school', color: const Color(0xFF5885AF), description: 'Sách vở, khóa học trực tuyến'),
  ExpenseCategory(id: 'incident', name: 'Phát sinh & Hiếu hỷ', iconName: 'card_giftcard', color: const Color(0xFFD97706), description: 'Đám cưới, sinh nhật, sửa chữa'),
  ExpenseCategory(id: 'other', name: 'Chi tiêu khác', iconName: 'more_horiz', color: const Color(0xFF6B7280), description: 'Khoản chi ngoài danh mục'),
];

final List<PresetItem> initialPresetItems = [
  PresetItem(id: 'p1', categoryId: 'food', name: 'Ăn sáng (Phở / Bún bò / Bánh mì)', price: 35000, marketPrice: 35000, unit: 'phần'),
  PresetItem(id: 'p2', categoryId: 'food', name: 'Cà phê sáng / Trà đá', price: 25000, marketPrice: 25000, unit: 'ly'),
  PresetItem(id: 'p3', categoryId: 'food', name: 'Cơm trưa văn phòng', price: 45000, marketPrice: 45000, unit: 'phần'),
  PresetItem(id: 'p4', categoryId: 'food', name: 'Cơm tối gia đình / Đi ăn ngoài', price: 60000, marketPrice: 60000, unit: 'người'),
  PresetItem(id: 'p5', categoryId: 'food', name: 'Đi chợ / Siêu thị rau thịt tươi', price: 150000, marketPrice: 150000, unit: 'ngày'),
  PresetItem(id: 'p6', categoryId: 'food', name: 'Trà sữa / Nước ép giải khát', price: 38000, marketPrice: 38000, unit: 'ly'),
  PresetItem(id: 'p10', categoryId: 'transport', name: 'Đổ xăng xe máy (Đầy bình)', price: 70000, marketPrice: 70000, unit: 'lần'),
  PresetItem(id: 'p11', categoryId: 'transport', name: 'Vé gửi xe (Ngày / Tháng)', price: 5000, marketPrice: 5000, unit: 'lượt'),
  PresetItem(id: 'p12', categoryId: 'transport', name: 'Đặt xe công nghệ (Grab / Be / Xanh SM)', price: 45000, marketPrice: 45000, unit: 'chuyến'),
  PresetItem(id: 'p13', categoryId: 'transport', name: 'Thay dầu nhớt & Bảo dưỡng xe', price: 120000, marketPrice: 120000, unit: 'lần'),
  PresetItem(id: 'p14', categoryId: 'transport', name: 'Rửa xe máy / Ô tô sạch sẽ', price: 30000, marketPrice: 30000, unit: 'lần'),
  PresetItem(id: 'p16', categoryId: 'home', name: 'Tiền thuê trọ / phòng ở', price: 3200000, marketPrice: 3200000, unit: 'tháng'),
  PresetItem(id: 'p17', categoryId: 'home', name: 'Tiền điện & Nước sinh hoạt', price: 450000, marketPrice: 450000, unit: 'tháng'),
  PresetItem(id: 'p18', categoryId: 'home', name: 'Gói cước 4G & Internet cáp quang', price: 220000, marketPrice: 220000, unit: 'tháng'),
  PresetItem(id: 'p20', categoryId: 'shopping', name: 'Quần áo & Trang phục cơ bản', price: 250000, marketPrice: 250000, unit: 'món'),
  PresetItem(id: 'p21', categoryId: 'shopping', name: 'Đồ dùng tiêu hao cá nhân', price: 85000, marketPrice: 85000, unit: 'combo'),
  PresetItem(id: 'p25', categoryId: 'health', name: 'Thuốc cảm cúm & Vitamin C', price: 65000, marketPrice: 65000, unit: 'liều'),
  PresetItem(id: 'p30', categoryId: 'education', name: 'Sách giáo trình / Kỹ năng sống', price: 110000, marketPrice: 110000, unit: 'cuốn'),
  PresetItem(id: 'p35', categoryId: 'incident', name: 'Mừng đám cưới / Sinh nhật bạn bè', price: 500000, marketPrice: 500000, unit: 'phong bì'),
  PresetItem(id: 'p40', categoryId: 'other', name: 'Cắt tóc & Gội đầu thư giãn', price: 80000, marketPrice: 80000, unit: 'lần'),
  PresetItem(id: 'p41', categoryId: 'other', name: 'Mua vé số / Cầu may', price: 20000, marketPrice: 20000, unit: 'tờ'),
];

final List<SavingsGoal> initialSavingsGoals = [
  SavingsGoal(
    id: 'sav-1',
    name: 'Quỹ Dự Phòng Khẩn Cấp (3-6 tháng)',
    targetAmount: 30000000,
    currentAmount: 0,
    icon: 'shield',
    note: 'Tiền mặt an toàn đề phòng sự cố bất ngờ',
  ),
  SavingsGoal(
    id: 'sav-2',
    name: 'Mua sắm thiết bị & Du lịch',
    targetAmount: 15000000,
    currentAmount: 0,
    icon: 'flight',
    note: 'Tích lũy mua sắm',
  ),
];