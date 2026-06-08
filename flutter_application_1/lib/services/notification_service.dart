import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(initializationSettings);
  }

  static Future<void> showClassReminder(String tenMonHoc) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'class_reminder_channel',
          'Nhắc nhở giờ học',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true, // Dùng âm thanh mặc định của hệ thống
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      'Lịch nhắc học',
      'Sinh viên chú ý: Đã đến giờ vào lớp môn $tenMonHoc!',
      details,
    );
  }

  static Future<void> requestPermissions() async {
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // Hàm này giờ không cần làm gì cả, chỉ để giữ cho code không lỗi
  static Future<void> playSuccessSound() async {}
}
