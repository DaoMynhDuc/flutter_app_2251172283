import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doctor_model.dart';
import '../repositories/doctor_repository.dart';
import 'doctor_detail_screen.dart';
import 'my_appointments_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _doctorRepo = DoctorRepository();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = "";
  String _selectedSpecialization = "All";

  // Danh sách các chuyên khoa (Hardcode hoặc lấy từ DB nếu có)
  final List<String> _specializations = ["All", "Cardiology", "Dermatology", "Pediatrics", "Orthopedics", "General"];

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // YÊU CẦU ĐỀ BÀI: AppBar có Mã Sinh Viên
      appBar: AppBar(
        title: const Text("Clinic App - 2251172283"),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: "Lịch hẹn của tôi",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAppointmentsScreen())),
          ),
          IconButton(icon: const Icon(Icons.exit_to_app), onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          // --- KHU VỰC TÌM KIẾM & LỌC (2 điểm) ---
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: "Tìm tên bác sĩ...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedSpecialization,
                  decoration: const InputDecoration(
                    labelText: "Lọc theo chuyên khoa",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                  ),
                  items: _specializations.map((spec) => DropdownMenuItem(value: spec, child: Text(spec))).toList(),
                  onChanged: (val) => setState(() => _selectedSpecialization = val!),
                ),
              ],
            ),
          ),

          // --- DANH SÁCH BÁC SĨ (4 điểm) ---
          Expanded(
            child: StreamBuilder<List<DoctorModel>>(
              stream: _doctorRepo.getAllDoctorsStream(), // Real-time
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Lỗi: ${snapshot.error}"));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                final allDoctors = snapshot.data ?? [];

                // Xử lý Lọc ở Client (kết hợp Search Text + Dropdown)
                final filteredDoctors = allDoctors.where((doc) {
                  final nameMatches = doc.fullName.toLowerCase().contains(_searchQuery.toLowerCase());
                  final specMatches = _selectedSpecialization == "All" || doc.specialization == _selectedSpecialization;
                  return nameMatches && specMatches;
                }).toList();

                if (filteredDoctors.isEmpty) return const Center(child: Text("Không tìm thấy bác sĩ nào."));

                return ListView.builder(
                  itemCount: filteredDoctors.length,
                  itemBuilder: (context, index) {
                    final doctor = filteredDoctors[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(doctor.fullName[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text("BS. ${doctor.fullName}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Khoa: ${doctor.specialization}"),
                            Text("Kinh nghiệm: ${doctor.experience} năm"),
                            Text("Đánh giá: ${doctor.rating} ⭐"),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("\$${doctor.consultationFee}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                            const Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                        onTap: () {
                          // Xem chi tiết
                          Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doctor)));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}