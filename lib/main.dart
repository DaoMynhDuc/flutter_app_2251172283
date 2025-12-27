import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // File này được tạo ra khi chạy 'flutterfire configure'
import 'screens/login_screen.dart';

void main() async {
  // 1. Đảm bảo Flutter Binding được khởi tạo trước khi gọi code bất đồng bộ
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Khởi tạo Firebase
  // Nếu bạn chưa có file firebase_options.dart (do lỗi cấu hình),
  // hãy chạy lệnh 'flutterfire configure' trong Terminal trước.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Chạy ứng dụng
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Tắt chữ DEBUG ở góc phải
      title: 'Clinic App',

      // Cấu hình Theme (Giao diện)
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), // Màu chủ đạo là Xanh dương
        useMaterial3: true, // Sử dụng Material Design 3 (hiện đại hơn)

        // Custom một chút cho Input Field đẹp hơn
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),

        // Custom nút bấm
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),

      // Màn hình đầu tiên khi mở app
      home: const LoginScreen(),
    );
  }
}