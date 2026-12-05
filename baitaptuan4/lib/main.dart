import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}


class Book {
  final String id;
  final String title;
  Book({required this.id, required this.title});
}

class Student {
  final String id;
  final String name;
  Student({required this.id, required this.name});
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản lý Thư viện',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LibraryScreen(),
    );
  }
}
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _selectedIndex = 0;

  final List<Student> _students = [
    Student(id: 'SV01', name: 'Nguyen Van A'),
    Student(id: 'SV02', name: 'Le Thi B'),
    Student(id: 'SV03', name: 'Tran Van C'),
  ];

  final List<Book> _books = [
    Book(id: 'B01', title: 'Sách 01'),
    Book(id: 'B02', title: 'Sách 02'),
  ];

  Student? _selectedStudent;
  final Set<String> _selectedBookIds = {};

  @override
  void initState() {
    super.initState();
    _selectedStudent = _students.first;
    _selectedBookIds.addAll(_books.map((b) => b.id));
  }

  void _changeStudent() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Chọn Sinh Viên', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ),
              ..._students.map((student) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(student.name),
                onTap: () {
                  setState(() {
                    _selectedStudent = student;
                  });
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }
  void _handleBorrowBooks() {
    if (_selectedStudent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn sinh viên!')),
      );
      return;
    }
    if (_selectedBookIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất một cuốn sách!')),
      );
      return;
    }

    final borrowedBooksTitle = _books
        .where((b) => _selectedBookIds.contains(b.id))
        .map((b) => b.title)
        .join(', ');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thông tin mượn sách', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sinh viên: ${_selectedStudent!.name}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('Sách đã mượn: $borrowedBooksTitle', style: const TextStyle(fontSize: 16)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Tuỳ chọn: Reset danh sách sau khi mượn
                // setState(() => _selectedBookIds.clear()); 
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header
              const Center(
                child: Text(
                  'Hệ thống\nQuản lý Thư viện',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Sinh viên section
              const Text(
                'Sinh viên',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 45,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _selectedStudent?.name ?? 'Chưa chọn',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 45,
                    child: ElevatedButton(
                      onPressed: _changeStudent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C75B5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Thay đổi',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Danh sách sách section
              const Text(
                'Danh sách sách',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: _books.asMap().entries.map((entry) {
                    final index = entry.key;
                    final book = entry.value;
                    final isLast = index == _books.length - 1;
                    
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 12.0),
                      child: _buildBookItem(
                        book.title,
                        _selectedBookIds.contains(book.id),
                        (val) {
                          setState(() {
                            if (val == true) {
                              _selectedBookIds.add(book.id);
                            } else {
                              _selectedBookIds.remove(book.id);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),

              // Thêm button
              Center(
                child: SizedBox(
                  width: 180,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _handleBorrowBooks,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2854A0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Thêm',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF4C75B5),
        unselectedItemColor: Colors.grey.shade400,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Quản lý',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'DS Sách',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Sinh viên',
          ),
        ],
      ),
    );
  }

  Widget _buildBookItem(String title, bool isChecked, ValueChanged<bool?> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!isChecked),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25), // Hình viên thuốc
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: isChecked,
                onChanged: onChanged,
                activeColor: const Color(0xFFB53F4C), // Màu đỏ hồng chuẩn mockup
                side: BorderSide(color: Colors.grey.shade400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}