import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import 'booking_screen.dart'; // Màn hình đặt lịch sẽ tạo ở dưới

class DoctorDetailScreen extends StatelessWidget {
  final DoctorModel doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("BS. ${doctor.fullName}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thông tin cơ bản
            Center(child: CircleAvatar(radius: 40, child: Text(doctor.fullName[0], style: const TextStyle(fontSize: 30)))),
            const SizedBox(height: 20),
            _buildInfoRow(Icons.medical_services, "Chuyên khoa", doctor.specialization),
            _buildInfoRow(Icons.school, "Bằng cấp", doctor.qualification),
            _buildInfoRow(Icons.work, "Kinh nghiệm", "${doctor.experience} năm"),
            _buildInfoRow(Icons.attach_money, "Phí khám", "\$${doctor.consultationFee}"),
            _buildInfoRow(Icons.star, "Đánh giá", "${doctor.rating}/5.0"),
            const Divider(height: 30),

            // Ngày giờ làm việc
            const Text("Ngày làm việc:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Wrap(spacing: 8, children: doctor.availableDays.map((d) => Chip(label: Text(d), backgroundColor: Colors.blue.shade50)).toList()),

            const SizedBox(height: 10),
            const Text("Khung giờ:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Wrap(spacing: 8, children: doctor.availableTimeSlots.map((t) => Chip(label: Text(t), backgroundColor: Colors.green.shade50)).toList()),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white
          ),
          onPressed: () {
            // Chuyển sang màn hình đặt lịch
            Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(doctor: doctor)));
          },
          child: const Text("ĐẶT LỊCH HẸN NGAY", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}