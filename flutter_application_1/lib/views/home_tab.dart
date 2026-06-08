import 'package:flutter/material.dart';
import '../models/sinh_vien.dart';

class HomeTab extends StatelessWidget {
  final SinhVien sinhVien;
  const HomeTab({super.key, required this.sinhVien});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. LỜI CHÀO
            Text(
              'Chào buổi sáng,',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            Text(
              sinhVien.hoTen,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 2. THẺ THÔNG TIN SINH VIÊN (PROFILE CARD)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // XỬ LÝ ẢNH ĐẠI DIỆN: Nếu null hiện Icon
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.blue[100],
                      backgroundImage:
                          (sinhVien.hinhAnh != null &&
                              sinhVien.hinhAnh!.isNotEmpty)
                          ? NetworkImage(
                              sinhVien.hinhAnh!,
                            ) // Load từ URL nếu có
                          : null,
                      child:
                          (sinhVien.hinhAnh == null ||
                              sinhVien.hinhAnh!.isEmpty)
                          ? const Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.blueAccent,
                            ) // Hiện Icon nếu null
                          : null,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MSSV: ${sinhVien.maSV}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Lớp: ${sinhVien.lop}'),
                          Text(
                            'Ngành: ${sinhVien.chuyenNganh}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // 3. LỊCH HỌC KẾ TIẾP (MÔ PHỎNG)
            const Text(
              'Lịch học môn kế tiếp',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.access_time, color: Colors.orange),
                  SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lập trình di động Flutter',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Phòng: PM.302 | 07:30 - 11:00'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // 4. THỐNG KÊ NHANH (TỔNG SỐ MÔN)
            Row(
              children: [
                _buildStatCard(
                  'Số môn học',
                  '08',
                  Icons.menu_book,
                  Colors.green,
                ),
                _buildStatCard('Điểm GPA', '3.6', Icons.star, Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget hỗ trợ vẽ các ô thống kê
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
