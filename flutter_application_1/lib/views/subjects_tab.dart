import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/mon_hoc.dart';
import '../services/notification_service.dart';

class SubjectsTab extends StatefulWidget {
  final String maSV;
  const SubjectsTab({super.key, required this.maSV});

  @override
  State<SubjectsTab> createState() => _SubjectsTabState();
}

class _SubjectsTabState extends State<SubjectsTab> {
  List<MonHoc> _danhSachMonHoc = [];
  Map<String, bool> _trangThaiReminders = {};

  // Các cờ quản lý trạng thái UX (Câu 6)
  bool _isLoading = true;
  bool _hasError = false;

  // Controllers cho Form nhập liệu
  final _maMonHocCtrl = TextEditingController();
  final _tenMonHocCtrl = TextEditingController();
  final _soTinChiCtrl = TextEditingController();
  final _phongHocCtrl = TextEditingController();
  final _thuCtrl = TextEditingController();
  final _gioBatDauCtrl = TextEditingController();
  final _gioKetThucCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDanhSachMonHoc();
  }

  // =======================================================
  // 1. LẤY DANH SÁCH MÔN HỌC (Hiển thị lên ListView)
  // =======================================================
  Future<void> _fetchDanhSachMonHoc() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final maSinhVien = widget.maSV.isNotEmpty ? widget.maSV : 'SV001';
    final url = Uri.parse(
      'http://10.0.2.2:5170/api/MonHoc/sinhvien/$maSinhVien',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final list = data.map((json) => MonHoc.fromJson(json)).toList();

        setState(() {
          _danhSachMonHoc = list;
          _isLoading = false;
        });

        for (var m in list) {
          _fetchTrangThaiNhacHoc(maSinhVien, m.maMonHoc);
        }
      } else {
        setState(() {
          _danhSachMonHoc = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      _showErrorSnackBar(
        'Không thể kết nối đến Máy chủ. Vui lòng kiểm tra mạng!',
      );
    }
  }

  Future<void> _fetchTrangThaiNhacHoc(String maSV, String maMonHoc) async {
    try {
      final url = Uri.parse(
        'http://10.0.2.2:5170/api/LichNhacHoc/trangthai/$maSV/$maMonHoc',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(
          () => _trangThaiReminders[maMonHoc] =
              jsonDecode(response.body)['trangThai'] ?? false,
        );
      }
    } catch (_) {}
  }

  // =======================================================
  // 2. THÊM MÔN HỌC MỚI (HTTP POST)
  // =======================================================
  Map<String, dynamic> _buildJsonData() {
    return {
      'maMonHoc': _maMonHocCtrl.text.trim(),
      'tenMonHoc': _tenMonHocCtrl.text.trim(),
      'soTinChi': int.tryParse(_soTinChiCtrl.text.trim()) ?? 3,
      'thu': int.tryParse(_thuCtrl.text.trim()) ?? 2,
      'phongHoc': _phongHocCtrl.text.trim(),
      'gioBatDau': _gioBatDauCtrl.text.isNotEmpty
          ? '${_gioBatDauCtrl.text.trim()}:00'
          : null,
      'gioKetThuc': _gioKetThucCtrl.text.isNotEmpty
          ? '${_gioKetThucCtrl.text.trim()}:00'
          : null,
    };
  }

  Future<void> _addMonHoc() async {
    if (_maMonHocCtrl.text.isEmpty || _tenMonHocCtrl.text.isEmpty) {
      _showErrorSnackBar('Vui lòng nhập Mã và Tên môn học!');
      return;
    }
    final maSinhVien = widget.maSV.isNotEmpty ? widget.maSV : 'SV001';
    final url = Uri.parse('http://10.0.2.2:5170/api/MonHoc/$maSinhVien');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_buildJsonData()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        NotificationService.playSuccessSound(); // Báo âm thành công
        await _fetchDanhSachMonHoc();
        if (mounted) {
          Navigator.pop(context);
          _showSuccessSnackBar('Đăng ký môn học thành công!');
        }
      } else {
        _showErrorSnackBar('Đăng ký thất bại. Môn học có thể đã tồn tại.');
      }
    } catch (e) {
      _showErrorSnackBar('Lỗi hệ thống: Không thể gửi dữ liệu.');
    }
  }

  // =======================================================
  // 3. CHỈNH SỬA THÔNG TIN (HTTP PUT)
  // =======================================================
  Future<void> _updateMonHoc(String maMonHocCu) async {
    final url = Uri.parse('http://10.0.2.2:5170/api/MonHoc/$maMonHocCu');
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_buildJsonData()),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        NotificationService.playSuccessSound();
        await _fetchDanhSachMonHoc();
        if (mounted) {
          Navigator.pop(context);
          _showSuccessSnackBar('Cập nhật môn học thành công!');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Lỗi hệ thống: Không thể cập nhật dữ liệu.');
    }
  }

  // =======================================================
  // 4. XÓA MÔN HỌC (HTTP DELETE)
  // =======================================================
  Future<void> _deleteMonHoc(String maMonHoc) async {
    final maSinhVien = widget.maSV.isNotEmpty ? widget.maSV : 'SV001';
    final url = Uri.parse(
      'http://10.0.2.2:5170/api/MonHoc/$maMonHoc/$maSinhVien',
    );
    try {
      final response = await http.delete(url);
      if (response.statusCode == 200 || response.statusCode == 204) {
        NotificationService.playSuccessSound();
        await _fetchDanhSachMonHoc();
        _showSuccessSnackBar('Đã hủy đăng ký môn học!');
      }
    } catch (e) {
      _showErrorSnackBar('Lỗi hệ thống: Không thể xóa môn học.');
    }
  }

  // =======================================================
  // GIAO DIỆN FORM VÀ THÔNG BÁO SNACKBAR
  // =======================================================
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Mở Form Nhập liệu (Dùng chung cho cả Thêm và Sửa)
  void _showForm(MonHoc? monHoc) {
    if (monHoc != null) {
      _maMonHocCtrl.text = monHoc.maMonHoc;
      _tenMonHocCtrl.text = monHoc.tenMonHoc;
      _soTinChiCtrl.text = monHoc.soTinChi.toString();
      _phongHocCtrl.text = monHoc.phongHoc;
      _thuCtrl.text = monHoc.thu.toString();
      _gioBatDauCtrl.text = monHoc.gioBatDau?.substring(0, 5) ?? '';
      _gioKetThucCtrl.text = monHoc.gioKetThuc?.substring(0, 5) ?? '';
    } else {
      _maMonHocCtrl.clear();
      _tenMonHocCtrl.clear();
      _soTinChiCtrl.clear();
      _phongHocCtrl.clear();
      _thuCtrl.clear();
      _gioBatDauCtrl.clear();
      _gioKetThucCtrl.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                monHoc == null ? 'ĐĂNG KÝ MÔN HỌC MỚI' : 'CHỈNH SỬA MÔN HỌC',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const Divider(),
              TextField(
                controller: _maMonHocCtrl,
                decoration: const InputDecoration(
                  labelText: 'Mã môn học (*)',
                  prefixIcon: Icon(Icons.qr_code),
                ),
              ),
              TextField(
                controller: _tenMonHocCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tên môn học (*)',
                  prefixIcon: Icon(Icons.book),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _soTinChiCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Số tín chỉ',
                        prefixIcon: Icon(Icons.format_list_numbered),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _thuCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Thứ (2-8)',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _phongHocCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phòng học',
                  prefixIcon: Icon(Icons.meeting_room),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _gioBatDauCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Giờ bắt đầu',
                        hintText: '07:30',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _gioKetThucCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Giờ kết thúc',
                        hintText: '09:30',
                        prefixIcon: Icon(Icons.access_time_filled),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.save),
                  label: Text(monHoc == null ? 'ĐĂNG KÝ' : 'CẬP NHẬT'),
                  onPressed: () => monHoc == null
                      ? _addMonHoc()
                      : _updateMonHoc(monHoc.maMonHoc),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Bảng chọn hành động khi LongPress
  void _showActionDialog(MonHoc monHoc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Tùy chọn môn: ${monHoc.tenMonHoc}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Chỉnh sửa thông tin'),
              onTap: () {
                Navigator.pop(ctx);
                _showForm(monHoc);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Hủy đăng ký môn này'),
              onTap: () {
                Navigator.pop(ctx);
                _deleteMonHoc(monHoc.maMonHoc);
              },
            ),
          ],
        ),
      ),
    );
  }

  // =======================================================
  // HIỂN THỊ GIAO DIỆN CHÍNH
  // =======================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách Môn học'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),

      // UX Xử lý tải dữ liệu và lỗi (Câu 6)
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'Không có kết nối đến Máy chủ!',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _fetchDanhSachMonHoc,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          : _danhSachMonHoc.isEmpty
          ? const Center(child: Text('Bạn chưa đăng ký môn học nào.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _danhSachMonHoc.length,
              itemBuilder: (context, index) {
                final m = _danhSachMonHoc[index];
                String chuoiGio =
                    (m.gioBatDau != null && m.gioBatDau!.isNotEmpty)
                    ? ' (${m.gioBatDau!.substring(0, 5)} - ${m.gioKetThuc?.substring(0, 5) ?? ''})'
                    : '';
                bool isSwitched = _trangThaiReminders[m.maMonHoc] ?? false;

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.menu_book),
                    ),
                    title: Text(
                      m.tenMonHoc,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Mã: ${m.maMonHoc} | Tín chỉ: ${m.soTinChi}\nPhòng: ${m.phongHoc} - Thứ ${m.thu}$chuoiGio',
                        style: TextStyle(color: Colors.grey[700], height: 1.3),
                      ),
                    ),
                    isThreeLine: true,

                    // YÊU CẦU: Tích hợp tính năng chạm giữ (LongPress)
                    onLongPress: () => _showActionDialog(m),

                    // Nút nhắc nhở (Câu 3)
                    trailing: Switch(
                      value: isSwitched,
                      activeColor: Colors.blueAccent,
                      onChanged: (val) async {
                        setState(() => _trangThaiReminders[m.maMonHoc] = val);
                        final url = Uri.parse(
                          'http://10.0.2.2:5170/api/LichNhacHoc/capnhat',
                        );
                        try {
                          final res = await http.post(
                            url,
                            headers: {'Content-Type': 'application/json'},
                            body: jsonEncode({
                              'maSV': widget.maSV,
                              'maMonHoc': m.maMonHoc,
                              'trangThai': val,
                            }),
                          );
                          if (res.statusCode == 200) {
                            NotificationService.playSuccessSound();
                            if (val)
                              NotificationService.showClassReminder(
                                m.tenMonHoc,
                              );
                          }
                        } catch (_) {}
                      },
                    ),
                  ),
                );
              },
            ),

      // YÊU CẦU: Thiết kế nút hành động "+"
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(null), // Mở form thêm mới
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add),
        label: const Text('Đăng ký môn'),
      ),
    );
  }
}
