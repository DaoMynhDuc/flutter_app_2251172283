import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Cần thêm package intl vào pubspec.yaml để lấy thứ trong tuần
import '../models/doctor_model.dart';

class DoctorRepository {
  final CollectionReference _doctorRef = FirebaseFirestore.instance.collection('doctors');
  final CollectionReference _apptRef = FirebaseFirestore.instance.collection('appointments');

  // 1. Thêm Doctor 
  Future<void> addDoctor(DoctorModel doctor) async {
    await _doctorRef.doc(doctor.doctorId).set(doctor.toMap());
  }

  // 2. Lấy Doctor theo ID
  Future<DoctorModel?> getDoctorById(String id) async {
    DocumentSnapshot doc = await _doctorRef.doc(id).get();
    if (doc.exists) {
      return DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả Doctors
  Stream<List<DoctorModel>> getAllDoctorsStream() {
    return _doctorRef.where('isActive', isEqualTo: true).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // 4. Tìm kiếm Doctors  - Tìm theo name hoặc specialization
  Future<List<DoctorModel>> searchDoctors(String query) async {
    // Lưu ý: Firestore không hỗ trợ tìm kiếm full-text search (như SQL LIKE %query%).
    // Cách tốt nhất cho bài thi là tải về và lọc ở client (nếu dữ liệu ít)
    // hoặc dùng thủ thuật startAt/endAt (nhưng chỉ tìm được theo prefix).

    // Ở đây mình dùng cách lọc Client-side để đảm bảo tìm được cả Name và Specialization chính xác nhất
    final snapshot = await _doctorRef.where('isActive', isEqualTo: true).get();

    final allDoctors = snapshot.docs
        .map((doc) => DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    if (query.isEmpty) return allDoctors;

    final lowerQuery = query.toLowerCase();
    return allDoctors.where((doc) {
      return doc.fullName.toLowerCase().contains(lowerQuery) ||
          doc.specialization.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // 5. Lọc Doctors theo Specialization
  Future<List<DoctorModel>> getDoctorsBySpecialization(String specialization) async {
    if (specialization == 'All' || specialization.isEmpty) {
      final snapshot = await _doctorRef.where('isActive', isEqualTo: true).get();
      return snapshot.docs.map((doc) => DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
    }

    QuerySnapshot snapshot = await _doctorRef
        .where('specialization', isEqualTo: specialization)
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 6. Lấy Doctors Available trong Time Slot
  // Input: date (yyyy-MM-dd), time (09:00)
  Future<List<DoctorModel>> getAvailableDoctors(String dateStr, String time) async {
    // Bước A: Chuyển đổi ngày để lấy "Thứ" (Monday, Tuesday...)
    DateTime date = DateTime.parse(dateStr); // Cần đảm bảo string đúng định dạng yyyy-MM-dd
    String weekday = DateFormat('EEEE').format(date); // Ví dụ: "Monday"

    // Bước B: Lấy tất cả bác sĩ đang hoạt động
    final allDocsSnapshot = await _doctorRef.where('isActive', isEqualTo: true).get();
    List<DoctorModel> candidates = allDocsSnapshot.docs
        .map((doc) => DoctorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    // Bước C: Lọc sơ bộ - Bác sĩ phải làm việc vào "Thứ" đó và có khung giờ đó
    candidates = candidates.where((doc) {
      return doc.availableDays.contains(weekday) &&
          doc.availableTimeSlots.contains(time);
    }).toList();

    // Bước D: Kiểm tra bảng 'appointments' xem ai đã bị đặt lịch rồi
    // Giả sử appointmentDate lưu timestamp lúc 00:00:00 của ngày đó
    final bookedSnapshot = await _apptRef
        .where('appointmentDate', isEqualTo: Timestamp.fromDate(date))
        .where('appointmentTime', isEqualTo: time)
        .where('status', isNotEqualTo: 'cancelled') // Chỉ quan tâm lịch chưa hủy
        .get();

    // Lấy danh sách ID bác sĩ đã bận
    Set<String> busyDoctorIds = bookedSnapshot.docs
        .map((doc) => doc['doctorId'] as String)
        .toSet();

    // Bước E: Loại bỏ bác sĩ bận khỏi danh sách ứng viên
    return candidates.where((doc) => !busyDoctorIds.contains(doc.doctorId)).toList();
  }
}