import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // Thư viện đọc ghi File cục bộ
import 'package:path_provider/path_provider.dart'; // Thư viện lấy đường dẫn Sandbox

import '../models/diem_sinh_vien.dart';
import '../models/sinh_vien.dart'; // IMPORT MODEL SINH VIÊN

class ScoresTab extends StatefulWidget {
  // THAY ĐỔI: Nhận toàn bộ object SinhVien để làm Báo cáo thay vì chỉ nhận maSV
  final SinhVien sinhVien;
  const ScoresTab({super.key, required this.sinhVien});

  @override
  State<ScoresTab> createState() => _ScoresTabState();
}

class _ScoresTabState extends State<ScoresTab> {
  List<DiemSinhVien> _tatCaDiem = [];
  List<DiemSinhVien> _diemHocKyHienTai = [];
  List<String> _danhSachHocKy = [];
  String? _hocKyDuocChon;
  bool _isLoading = true;

  double _gpa = 0.0;
  int _tongSoTinChi = 0;
  String _xepLoai = 'Chưa xếp loại';

  @override
  void initState() {
    super.initState();
    _fetchDiemSo();
  }

  Future<void> _fetchDiemSo() async {
    final maSinhVien = widget.sinhVien.maSV.isNotEmpty
        ? widget.sinhVien.maSV
        : 'SV001';
    final url = Uri.parse('http://10.0.2.2:5170/api/Diem/sinhvien/$maSinhVien');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final list = data.map((json) => DiemSinhVien.fromJson(json)).toList();

        final hocKys = list.map((e) => e.hocKy).toSet().toList();
        hocKys.sort();

        setState(() {
          _tatCaDiem = list;
          _danhSachHocKy = hocKys;
          _isLoading = false;

          if (_danhSachHocKy.isNotEmpty) {
            _hocKyDuocChon = _danhSachHocKy.first;
            _xuLyLocVaTinhGPA(_hocKyDuocChon!);
          }
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double _chuyenDiemHe4(double diemHe10) {
    if (diemHe10 >= 8.5) return 4.0;
    if (diemHe10 >= 8.0) return 3.5;
    if (diemHe10 >= 7.0) return 3.0;
    if (diemHe10 >= 6.5) return 2.5;
    if (diemHe10 >= 5.5) return 2.0;
    if (diemHe10 >= 5.0) return 1.5;
    if (diemHe10 >= 4.0) return 1.0;
    return 0.0;
  }

  void _xuLyLocVaTinhGPA(String hocKy) {
    final danhSachLoc = _tatCaDiem
        .where((element) => element.hocKy == hocKy)
        .toList();

    double tongDiemHe4NhanTinChi = 0.0;
    int tongTinChi = 0;

    for (var item in danhSachLoc) {
      double diemHe4 = _chuyenDiemHe4(item.diemTongKet);
      tongDiemHe4NhanTinChi += (diemHe4 * item.soTinChi);
      tongTinChi += item.soTinChi;
    }

    double gpaHocKy = tongTinChi > 0
        ? (tongDiemHe4NhanTinChi / tongTinChi)
        : 0.0;

    String ketQuaXepLoai = 'Kém';
    if (gpaHocKy >= 3.6)
      ketQuaXepLoai = 'Xuất sắc';
    else if (gpaHocKy >= 3.2)
      ketQuaXepLoai = 'Giỏi';
    else if (gpaHocKy >= 2.5)
      ketQuaXepLoai = 'Khá';
    else if (gpaHocKy >= 2.0)
      ketQuaXepLoai = 'Trung bình';
    else if (gpaHocKy >= 1.0)
      ketQuaXepLoai = 'Yếu';

    setState(() {
      _diemHocKyHienTai = danhSachLoc;
      _gpa = gpaHocKy;
      _tongSoTinChi = tongTinChi;
      _xepLoai = ketQuaXepLoai;
    });
  }

  Color _mauXepLoai() {
    switch (_xepLoai) {
      case 'Xuất sắc':
        return Colors.red;
      case 'Giỏi':
        return Colors.orangeAccent;
      case 'Khá':
        return Colors.blue;
      case 'Trung bình':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // ====================================================================
  // GIẢI THUẬT CÂU 5: XUẤT KẾT QUẢ HỌC TẬP RA FILE JSON
  // ====================================================================
  Future<void> _xuatKetQuaHocTap() async {
    if (_diemHocKyHienTai.isEmpty || _hocKyDuocChon == null) {
      _showAlertDialog('Lỗi', 'Không có dữ liệu điểm để xuất!', Colors.red);
      return;
    }

    try {
      // 1. Gom toàn bộ Hồ sơ sinh viên, GPA và Danh sách điểm thành 1 mảng Map
      final Map<String, dynamic> duLieuBaoCao = {
        'thongTinSinhVien': {
          'maSV': widget.sinhVien.maSV,
          'hoTen': widget.sinhVien.hoTen,
          'lop': widget.sinhVien.lop,
          'chuyenNganh': widget.sinhVien.chuyenNganh,
        },
        'ketQuaTongKet': {
          'hocKy': _hocKyDuocChon,
          'tongSoTinChi': _tongSoTinChi,
          'gpaHe4': double.parse(_gpa.toStringAsFixed(2)),
          'xepLoaiHocLuc': _xepLoai,
        },
        'chiTietCacMon': _diemHocKyHienTai
            .map(
              (d) => {
                'maMonHoc': d.maMonHoc,
                'tenMonHoc': d.tenMonHoc,
                'soTinChi': d.soTinChi,
                'diemQuaTrinh': d.diemQuaTrinh,
                'diemThi': d.diemThi,
                'diemTongKet': d.diemTongKet,
              },
            )
            .toList(),
      };

      // 2. Chuyển Map thành chuỗi JSON (sử dụng withIndent để định dạng format đẹp)
      String jsonString = const JsonEncoder.withIndent(
        '  ',
      ).convert(duLieuBaoCao);

      // 3. Lấy đường dẫn thư mục an toàn của App trên Emulator
      final directory = await getApplicationDocumentsDirectory();

      // 4. Khởi tạo file .json và ghi dữ liệu xuống
      final String tenFile =
          'BaoCao_${widget.sinhVien.maSV}_$_hocKyDuocChon.json';
      final File file = File('${directory.path}/$tenFile');
      await file.writeAsString(jsonString);

      // 5. Bắn thông báo hiển thị đường dẫn thành công
      _showAlertDialog(
        'Xuất file thành công',
        'File đã được lưu tại:\n\n${file.path}',
        Colors.green,
      );
    } catch (e) {
      _showAlertDialog('Lỗi hệ thống', 'Không thể ghi file: $e', Colors.red);
    }
  }

  // Hộp thoại thông báo
  void _showAlertDialog(String title, String message, Color titleColor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: TextStyle(color: titleColor, fontWeight: FontWeight.bold),
        ),
        content: Text(message, style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đã hiểu', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng điểm sinh viên'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tatCaDiem.isEmpty
          ? const Center(child: Text('Chưa có dữ liệu điểm số.'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DropdownButtonFormField<String>(
                    value: _hocKyDuocChon,
                    decoration: const InputDecoration(
                      labelText: 'Chọn Học Kỳ',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    items: _danhSachHocKy.map((String hk) {
                      return DropdownMenuItem<String>(
                        value: hk,
                        child: Text('Học kỳ: $hk'),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _hocKyDuocChon = value;
                          _xuLyLocVaTinhGPA(value);
                        });
                      }
                    },
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _diemHocKyHienTai.length,
                    itemBuilder: (ctx, index) {
                      final item = _diemHocKyHienTai[index];
                      final diemHe4 = _chuyenDiemHe4(item.diemTongKet);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(
                            item.tenMonHoc,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mã: ${item.maMonHoc} | Tín chỉ: ${item.soTinChi}',
                              ),
                              Text(
                                'QT: ${item.diemQuaTrinh} | Thi: ${item.diemThi}',
                                style: const TextStyle(
                                  color: Colors.deepOrange,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item.diemTongKet >= 5.0
                                  ? Colors.blue[50]
                                  : Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.diemTongKet.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: item.diemTongKet >= 5.0
                                        ? Colors.blue
                                        : Colors.red,
                                  ),
                                ),
                                Text(
                                  'Hệ 4: $diemHe4',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tổng số tín chỉ:',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              '$_tongSoTinChi',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'GPA Hệ 4.0:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _gpa.toStringAsFixed(2),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Xếp loại học lực:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _mauXepLoai(),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _xepLoai,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // NÚT CHỨC NĂNG XUẤT FILE CỦA CÂU 5
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.file_download),
                            label: const Text(
                              'XUẤT KẾT QUẢ HỌC TẬP',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: _xuatKetQuaHocTap,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
