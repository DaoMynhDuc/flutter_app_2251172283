import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';
import '../repositories/appointment_repository.dart';

class BookingScreen extends StatefulWidget {
  final DoctorModel doctor;
  const BookingScreen({super.key, required this.doctor});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _repository = AppointmentRepository();
  final _reasonController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isLoading = false;

  // Chọn ngày
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)), // Mặc định là ngày mai
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      // Validate: Ngày chọn phải nằm trong availableDays của bác sĩ
      // Dùng DateFormat('EEEE') để lấy tên thứ (Monday, Tuesday...)
      String weekday = DateFormat('EEEE').format(picked);

      if (!widget.doctor.availableDays.contains(weekday)) {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Bác sĩ không làm việc vào $weekday. Vui lòng chọn ngày khác."))
          );
        }
        return;
      }
      setState(() => _selectedDate = picked);
    }
  }

  // Xử lý nút Đặt lịch
  Future<void> _submitBooking() async {
    if (_selectedDate == null || _selectedTime == null || _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")));
      return;
    }

    // Hiển thị Dialog Xác nhận (2 điểm)
    final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Xác nhận đặt lịch"),
          content: Text("Bác sĩ: ${widget.doctor.fullName}\nNgày: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}\nGiờ: $_selectedTime"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Xác nhận")),
          ],
        )
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        final prefs = await SharedPreferences.getInstance();
        final patientId = prefs.getString('currentPatientId');

        if (patientId == null) throw Exception("Phiên đăng nhập hết hạn");

        // Gọi Repository
        await _repository.createAppointment(
          patientId,
          widget.doctor.doctorId,
          Timestamp.fromDate(_selectedDate!), // Set giờ về 00:00 theo logic repository
          _selectedTime!,
          _reasonController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đặt lịch thành công!"), backgroundColor: Colors.green));
          Navigator.pop(context); // Quay về
          Navigator.pop(context); // Quay về trang chủ
        }
      } catch (e) {
        if (mounted) {
          // Báo lỗi (Ví dụ: Trùng lịch)
          String msg = e.toString().replaceAll("Exception: ", "");
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $msg"), backgroundColor: Colors.red));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đặt lịch hẹn")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bác sĩ: ${widget.doctor.fullName}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            // 1. Chọn ngày
            const Text("Chọn ngày khám:", style: TextStyle(fontWeight: FontWeight.bold)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_selectedDate == null ? "Chạm để chọn ngày" : DateFormat('dd/MM/yyyy (EEEE)').format(_selectedDate!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 10),

            // 2. Chọn giờ (Dropdown từ availableTimeSlots)
            const Text("Chọn giờ khám:", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: _selectedTime,
              hint: const Text("Chọn khung giờ"),
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: widget.doctor.availableTimeSlots.map((slot) => DropdownMenuItem(value: slot, child: Text(slot))).toList(),
              onChanged: (val) => setState(() => _selectedTime = val),
            ),
            const SizedBox(height: 20),

            // 3. Lý do
            const Text("Lý do khám:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Mô tả triệu chứng..."),
            ),
            const SizedBox(height: 30),

            // Nút Submit
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                child: _isLoading ? const CircularProgressIndicator() : const Text("XÁC NHẬN ĐẶT LỊCH"),
              ),
            )
          ],
        ),
      ),
    );
  }
}