import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'services/notification_service.dart';
import 'models/sinh_vien.dart';
import 'views/login_screen.dart';
import 'views/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();

  // Dòng này bắt buộc phải có để Android 13+ cho phép hiện thông báo
  await NotificationService.requestPermissions();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Life',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: false),
      // Mở màn hình kiểm tra trạng thái đăng nhập đầu tiên
      home: const SplashScreen(),
    );
  }
}

// MÀN HÌNH CHỜ (SPLASH SCREEN) - QUẢN LÝ LUỒNG ĐĂNG NHẬP
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // 1. Kiểm tra bộ nhớ tạm
    final prefs = await SharedPreferences.getInstance();
    final savedMaSV = prefs.getString('maSV_logged_in');

    if (savedMaSV != null && savedMaSV.isNotEmpty) {
      try {
        // 2. Nếu có mã SV đang lưu, gọi API để lấy full thông tin Sinh viên
        final url = Uri.parse('http://10.0.2.2:5170/api/SinhVien/$savedMaSV');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final sinhVien = SinhVien.fromJson(jsonDecode(response.body));

          // 3. Chuyển thẳng vào Dashboard, bỏ qua màn hình Login
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => DashboardScreen(sinhVien: sinhVien),
              ),
            );
            return;
          }
        }
      } catch (e) {
        // Lỗi mạng, sẽ rơi xuống hiển thị màn hình Login
      }
    }

    // Nếu không có mã lưu hoặc API lỗi, hiển thị màn hình Đăng nhập
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 80, color: Colors.blueAccent),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text(
              'Đang kiểm tra đăng nhập...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
