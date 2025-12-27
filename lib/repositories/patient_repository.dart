import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';

class PatientRepository {
  final CollectionReference _patientRef = FirebaseFirestore.instance.collection('patients');
  final CollectionReference _appointmentRef = FirebaseFirestore.instance.collection('appointments');

  // 1. Thêm Patient
  Future<void> addPatient(PatientModel patient) async {
    // Sử dụng set để lưu với document ID do mình chỉ định (patient.patientId)
    await _patientRef.doc(patient.patientId).set(patient.toMap());
  }

  // 2. Lấy Patient theo ID
  Future<PatientModel?> getPatientById(String id) async {
    DocumentSnapshot doc = await _patientRef.doc(id).get();
    if (doc.exists) {
      return PatientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả Patients
  Stream<List<PatientModel>> getAllPatientsStream() {
    return _patientRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => PatientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // (Optional: Hàm lấy danh sách dạng Future nếu không muốn dùng Stream)
  Future<List<PatientModel>> getAllPatients() async {
    QuerySnapshot snapshot = await _patientRef.get();
    return snapshot.docs
        .map((doc) => PatientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 4. Cập nhật Patient
  Future<void> updatePatient(String id, Map<String, dynamic> data) async {
    // Chỉ cập nhật các trường được truyền vào trong map 'data'
    await _patientRef.doc(id).update(data);
  }

  // 5. Xóa Patient  - Có kiểm tra điều kiện
  Future<void> deletePatient(String patientId) async {
    // BƯỚC 1: Kiểm tra xem bệnh nhân có lịch hẹn nào đang "scheduled" không
    // Cần query sang collection 'appointments'
    final activeAppointments = await _appointmentRef
        .where('patientId', isEqualTo: patientId)
        .where('status', isEqualTo: 'scheduled')
        .get();

    if (activeAppointments.docs.isNotEmpty) {
      // Nếu tìm thấy lịch hẹn đang chờ -> Chặn không cho xóa
      throw Exception("Không thể xóa bệnh nhân này vì đang có lịch hẹn chưa hoàn thành (Scheduled).");
    }

    // BƯỚC 2: Nếu không có lịch hẹn nào vướng bận -> Tiến hành xóa
    await _patientRef.doc(patientId).delete();
  }
}