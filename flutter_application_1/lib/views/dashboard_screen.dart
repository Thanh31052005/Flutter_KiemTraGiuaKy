import 'package:flutter/material.dart';
import '../models/sinh_vien.dart';
import 'home_tab.dart';
import 'subjects_tab.dart';
import 'scores_tab.dart';
import 'map_tab.dart';

class DashboardScreen extends StatefulWidget {
  final SinhVien sinhVien;
  const DashboardScreen({super.key, required this.sinhVien});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  // Danh sách các tab (Mới có HomeTab, các tab sau sẽ thêm dần)
  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      HomeTab(sinhVien: widget.sinhVien), // Tab 1: Trang chủ
      SubjectsTab(maSV: widget.sinhVien.maSV), // Tab 2: Môn học
      ScoresTab(sinhVien: widget.sinhVien),
      const MapTab(), // Tab 3: Bản đồ
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),

        // --- 3 DÒNG NÀY LÀ CHÌA KHÓA ĐỂ GỌI NÓ HIỆN VỀ ---
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Môn học'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Điểm số',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Bản đồ'),
        ],
      ),
    );
  }
}
