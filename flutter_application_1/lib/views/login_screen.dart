import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sinh_vien.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _maSVCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    final maSV = _maSVCtrl.text.trim();
    if (maSV.isEmpty) {
      _showErrorSnackBar('Vui lòng nhập Mã sinh viên!');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. GỌI API KIỂM TRA MÃ SINH VIÊN CÓ TỒN TẠI KHÔNG
      final url = Uri.parse('http://10.0.2.2:5170/api/SinhVien/$maSV');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // 2. NẾU HỢP LỆ: Parse dữ liệu sinh viên
        final sinhVien = SinhVien.fromJson(jsonDecode(response.body));

        // 3. LƯU LẠI TRẠNG THÁI ĐĂNG NHẬP BẰNG SHARED PREFERENCES
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('maSV_logged_in', sinhVien.maSV);

        // 4. CHUYỂN HƯỚNG VÀO DASHBOARD VÀ TRUYỀN DỮ LIỆU ĐI
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(sinhVien: sinhVien),
            ),
          );
        }
      } else if (response.statusCode == 404) {
        _showErrorSnackBar('Mã sinh viên không tồn tại trong hệ thống!');
      } else {
        _showErrorSnackBar('Lỗi máy chủ: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Lỗi kết nối mạng. Vui lòng kiểm tra lại!');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school, size: 100, color: Colors.blueAccent),
                const SizedBox(height: 20),
                const Text(
                  'CỔNG THÔNG TIN SINH VIÊN',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _maSVCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nhập Mã Sinh Viên',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) =>
                      _handleLogin(), // Nhấn Enter trên bàn phím để login
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'ĐĂNG NHẬP',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
