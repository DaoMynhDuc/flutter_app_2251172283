import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Cần package intl để lấy thứ trong tuần
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';

class AppointmentRepository {
  final CollectionReference _apptRef = FirebaseFirestore.instance.collection('appointments');
  final CollectionReference _doctorRef = FirebaseFirestore.instance.collection('doctors');

  // 1. Đặt Lịch Hẹn (6 điểm)
  // Input: patientId, doctorId, appointmentDate (Timestamp), time (String), reason
  Future<void> createAppointment(
      String patientId,
      String doctorId,
      Timestamp appointmentDate,
      String time,
      String reason,
      ) async {
    // --- BƯỚC A: KIỂM TRA BÁC SĨ CÓ LÀM VIỆC GIỜ ĐÓ KHÔNG ---
    final docSnapshot = await _doctorRef.doc(doctorId).get();
    if (!docSnapshot.exists) {
      throw Exception("Bác sĩ không tồn tại.");
    }

    final doctor = DoctorModel.fromMap(docSnapshot.data() as Map<String, dynamic>, doctorId);

    // Lấy thứ trong tuần từ appointmentDate (Ví dụ: "Monday")
    // Lưu ý: Cần import package:intl
    String weekday = DateFormat('EEEE').format(appointmentDate.toDate());

    // Check 1: Bác sĩ có làm việc ngày hôm đó không?
    if (!doctor.availableDays.contains(weekday)) {
      throw Exception("Bác sĩ không làm việc vào $weekday.");
    }

    // Check 2: Bác sĩ có làm việc khung giờ đó không?
    if (!doctor.availableTimeSlots.contains(time)) {
      throw Exception("Bác sĩ không có khung giờ $time.");
    }

    // --- BƯỚC B: KIỂM TRA TRÙNG LỊCH (Concurrency Check) ---
    // Tìm xem có lịch nào cùng Bác sĩ + Cùng Ngày + Cùng Giờ + Chưa hủy
    final conflictQuery = await _apptRef
        .where('doctorId', isEqualTo: doctorId)
        .where('appointmentDate', isEqualTo: appointmentDate)
        .where('appointmentTime', isEqualTo: time)
        .where('status', isNotEqualTo: 'cancelled') // Bỏ qua các lịch đã hủy
        .get();

    if (conflictQuery.docs.isNotEmpty) {
      throw Exception("Khung giờ này bác sĩ đã có người đặt rồi.");
    }

    // --- BƯỚC C: TẠO APPOINTMENT ---
    // Tạo ID mới tự động
    final newDocRef = _apptRef.doc();

    final newAppointment = AppointmentModel(
      appointmentId: newDocRef.id,
      patientId: patientId,
      doctorId: doctorId,
      appointmentDate: appointmentDate.toDate(),
      appointmentTime: time,
      reason: reason,
      status: 'scheduled', // Mặc định là scheduled
      createdAt: DateTime.now(),
    );

    await newDocRef.set(newAppointment.toMap());
  }

  // 2. Xác nhận Lịch Hẹn (2 điểm)
  Future<void> confirmAppointment(String appointmentId) async {
    await _apptRef.doc(appointmentId).update({
      'status': 'confirmed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 3. Hoàn thành Lịch Hẹn (3 điểm)
  Future<void> completeAppointment(
      String appointmentId,
      String diagnosis,
      String prescription,
      ) async {
    await _apptRef.doc(appointmentId).update({
      'status': 'completed',
      'diagnosis': diagnosis,
      'prescription': prescription,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 4. Hủy Lịch Hẹn (2 điểm)
  Future<void> cancelAppointment(String appointmentId) async {
    await _apptRef.doc(appointmentId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 5. Lấy Lịch Hẹn (1 điểm)

  // 5a. Lấy theo Patient
  Future<List<AppointmentModel>> getAppointmentsByPatient(String patientId) async {
    final snapshot = await _apptRef
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true) // Sắp xếp ngày mới nhất lên đầu
        .get();

    return snapshot.docs
        .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 5b. Lấy theo Doctor
  Future<List<AppointmentModel>> getAppointmentsByDoctor(String doctorId) async {
    final snapshot = await _apptRef
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('appointmentDate', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 5c. Lấy theo Ngày (Date)
  Future<List<AppointmentModel>> getAppointmentsByDate(String dateStr) async {
    // dateStr format: yyyy-MM-dd
    DateTime date = DateTime.parse(dateStr);
    // Giả định logic là lưu Date ở dạng 00:00:00
    Timestamp timestamp = Timestamp.fromDate(date);

    final snapshot = await _apptRef
        .where('appointmentDate', isEqualTo: timestamp)
        .get();

    return snapshot.docs
        .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // HÀM BỔ SUNG: Stream để hỗ trợ Real-time (Phần 4 & 5 yêu cầu)
  Stream<List<AppointmentModel>> getAppointmentsByPatientStream(String patientId) {
    return _apptRef
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }
}