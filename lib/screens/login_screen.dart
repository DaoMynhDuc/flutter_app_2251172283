import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart'; // Màn hình chính (sẽ tạo ở phần sau)
import 'register_screen.dart';
import '../models/patient_model.dart';
import '../utils/data_seeder.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập Email")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Tìm Patient có email trùng khớp
      final snapshot = await FirebaseFirestore.instance
          .collection('patients')
          .where('email', isEqualTo: _emailController.text.trim())
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final patient = PatientModel.fromMap(doc.data(), doc.id);

        // Lưu session đăng nhập
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('currentPatientId', patient.patientId);
        await prefs.setString('currentPatientName', patient.fullName);

        if (mounted) {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()) // Chuyển sang màn hình chính
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email không tồn tại! Vui lòng đăng ký.")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng nhập")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_hospital, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("ĐĂNG NHẬP"),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              child: const Text("Chưa có tài khoản? Đăng ký ngay"),
            ),
            TextButton.icon(
              icon: const Icon(Icons.cloud_upload, color: Colors.red),
              label: const Text("Tạo Dữ Liệu Mẫu", style: TextStyle(color: Colors.red)),
              onPressed: () async {
                // Hiển thị loading
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đang tạo dữ liệu...")));

                final seeder = DataSeeder();
                await seeder.seedDoctors();
                await seeder.seedPatients();
                await seeder.seedAppointments();

                if(context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Xong! Hãy thử đăng nhập với email 'test@student.com'")));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}