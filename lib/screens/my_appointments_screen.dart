import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart'; // Import thêm model bác sĩ
import '../repositories/appointment_repository.dart';
import '../repositories/doctor_repository.dart'; // Import thêm repo bác sĩ

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final _apptRepo = AppointmentRepository();
  final _doctorRepo = DoctorRepository(); // Khởi tạo repo bác sĩ
  String? _patientId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _patientId = prefs.getString('currentPatientId');
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  Future<void> _cancelAppointment(String apptId) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Hủy lịch hẹn"),
          content: const Text("Bạn có chắc chắn muốn hủy không?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Không")),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Đồng ý")),
          ],
        )
    );

    if (confirm == true) {
      await _apptRepo.cancelAppointment(apptId);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã hủy lịch hẹn.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_patientId == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text("Lịch hẹn của tôi")),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: _apptRepo.getAppointmentsByPatientStream(_patientId!),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Lỗi: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final list = snapshot.data ?? [];
          if (list.isEmpty) return const Center(child: Text("Bạn chưa có lịch hẹn nào."));

          return ListView.builder(
            itemCount: list.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final appt = list[index];
              final dateStr = DateFormat('dd/MM/yyyy').format(appt.appointmentDate);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                // Dùng FutureBuilder để lấy tên bác sĩ từ ID
                child: FutureBuilder<DoctorModel?>(
                    future: _doctorRepo.getDoctorById(appt.doctorId),
                    builder: (context, doctorSnapshot) {
                      // Nếu đang tải hoặc chưa có tên, hiện "Loading..." hoặc ID
                      final doctorName = doctorSnapshot.data?.fullName ?? "Đang tải tên BS...";

                      return ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(appt.status).withOpacity(0.2),
                          child: Icon(Icons.calendar_today, color: _getStatusColor(appt.status)),
                        ),
                        // HIỂN THỊ TÊN BÁC SĨ LÀM TIÊU ĐỀ CHÍNH
                        title: Text(
                            "BS. $doctorName",
                            style: const TextStyle(fontWeight: FontWeight.bold)
                        ),
                        // HIỂN THỊ NGÀY GIỜ Ở DÒNG DƯỚI
                        subtitle: Text("$dateStr - ${appt.appointmentTime}"),

                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Lý do khám: ${appt.reason}", style: const TextStyle(fontSize: 16)),
                                const SizedBox(height: 10),

                                // Hiển thị trạng thái
                                Row(
                                  children: [
                                    const Text("Trạng thái: "),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: _getStatusColor(appt.status),
                                          borderRadius: BorderRadius.circular(12)
                                      ),
                                      child: Text(
                                          appt.status.toUpperCase(),
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
                                      ),
                                    ),
                                  ],
                                ),

                                if (appt.status == 'completed') ...[
                                  const Divider(height: 30),
                                  Text("Chẩn đoán: ${appt.diagnosis ?? '---'}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Text("Đơn thuốc: ${appt.prescription ?? '---'}"),
                                ],

                                if (appt.status == 'scheduled' || appt.status == 'confirmed')
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.cancel, color: Colors.red),
                                      label: const Text("Hủy lịch", style: TextStyle(color: Colors.red)),
                                      onPressed: () => _cancelAppointment(appt.appointmentId),
                                    ),
                                  )
                              ],
                            ),
                          )
                        ],
                      );
                    }
                ),
              );
            },
          );
        },
      ),
    );
  }
}