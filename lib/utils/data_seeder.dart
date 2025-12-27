import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';
import '../models/patient_model.dart';
import '../models/appointment_model.dart';

class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hàm chạy tất cả
  Future<void> seedAll() async {
    await seedPatients();
    await seedDoctors();
    await seedAppointments();
  }

  // --- 1. SEED 5 PATIENTS (Bệnh nhân) ---
  Future<void> seedPatients() async {
    final batch = _firestore.batch();
    final colRef = _firestore.collection('patients');

    List<PatientModel> list = [
      // User chính để test (TK: test / ID: patient_test)
      PatientModel(
        patientId: 'patient_test',
        email: 'test', // Nhập 'test' cho nhanh
        fullName: 'Nguyễn Văn Test (SV)',
        phoneNumber: '0909999999',
        dateOfBirth: DateTime(2003, 1, 1),
        gender: 'Male',
        address: 'KTX Khu B, ĐHQG',
        bloodType: 'O',
        allergies: ['Peanuts'],
        emergencyContact: 'Mom: 0123456789',
        createdAt: DateTime.now(),
      ),
      PatientModel(
        patientId: 'patient_2',
        email: 'lan@gmail.com',
        fullName: 'Trần Thị Lan',
        phoneNumber: '0901111111',
        dateOfBirth: DateTime(1995, 5, 20),
        gender: 'Female',
        address: 'Quận 1, HCM',
        allergies: [],
        emergencyContact: 'Husband: 0902222222',
        createdAt: DateTime.now(),
      ),
      PatientModel(
        patientId: 'patient_3',
        email: 'hung@gmail.com',
        fullName: 'Lê Văn Hùng',
        phoneNumber: '0903333333',
        dateOfBirth: DateTime(1980, 8, 15),
        gender: 'Male',
        address: 'Hà Nội',
        bloodType: 'A',
        allergies: ['Hải sản'],
        emergencyContact: 'Wife: 0904444444',
        createdAt: DateTime.now(),
      ),
      PatientModel(
        patientId: 'patient_4',
        email: 'baby@gmail.com',
        fullName: 'Bé Bi (Nhi đồng)',
        phoneNumber: '0905555555',
        dateOfBirth: DateTime(2020, 1, 1),
        gender: 'Male',
        address: 'Đà Nẵng',
        allergies: ['Phấn hoa'],
        emergencyContact: 'Dad: 0906666666',
        createdAt: DateTime.now(),
      ),
      PatientModel(
        patientId: 'patient_5',
        email: 'elder@gmail.com',
        fullName: 'Cụ Ông Vui Tính',
        phoneNumber: '0907777777',
        dateOfBirth: DateTime(1950, 12, 12),
        gender: 'Male',
        address: 'Cần Thơ',
        bloodType: 'AB',
        allergies: [],
        emergencyContact: 'Son: 0908888888',
        createdAt: DateTime.now(),
      ),
    ];

    for (var item in list) {
      batch.set(colRef.doc(item.patientId), item.toMap());
    }
    await batch.commit();
    print("✅ Đã tạo 5 Patients");
  }

  // --- 2. SEED 8 DOCTORS (Bác sĩ) ---
  Future<void> seedDoctors() async {
    final batch = _firestore.batch();
    final colRef = _firestore.collection('doctors');

    List<DoctorModel> list = [
      // Tim mạch
      DoctorModel(
        doctorId: 'doc_1',
        email: 'doc1@clinic.com',
        fullName: 'Dr. Nguyen Van Tim (Cardiology)',
        phoneNumber: '0901000001',
        specialization: 'Cardiology',
        qualification: 'PhD',
        experience: 15,
        consultationFee: 50.0,
        availableDays: ['Monday', 'Wednesday', 'Friday'],
        availableTimeSlots: ['09:00', '10:00', '14:00'],
        rating: 4.9,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      DoctorModel(
        doctorId: 'doc_2',
        email: 'doc2@clinic.com',
        fullName: 'Dr. Tran Van Mach (Cardiology)',
        phoneNumber: '0901000002',
        specialization: 'Cardiology',
        qualification: 'Master',
        experience: 8,
        consultationFee: 40.0,
        availableDays: ['Tuesday', 'Thursday'],
        availableTimeSlots: ['08:00', '16:00'],
        rating: 4.5,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      // Da liễu
      DoctorModel(
        doctorId: 'doc_3',
        email: 'doc3@clinic.com',
        fullName: 'Dr. Le Thi Da (Dermatology)',
        phoneNumber: '0901000003',
        specialization: 'Dermatology',
        qualification: 'Specialist I',
        experience: 10,
        consultationFee: 35.0,
        availableDays: ['Monday', 'Tuesday', 'Wednesday'],
        availableTimeSlots: ['09:00', '15:00'],
        rating: 4.7,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      // Nhi khoa
      DoctorModel(
        doctorId: 'doc_4',
        email: 'doc4@clinic.com',
        fullName: 'Dr. Pham Van Nhi (Pediatrics)',
        phoneNumber: '0901000004',
        specialization: 'Pediatrics',
        qualification: 'PhD',
        experience: 20,
        consultationFee: 45.0,
        availableDays: ['Saturday', 'Sunday'],
        availableTimeSlots: ['08:00', '09:00', '10:00'],
        rating: 5.0,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      DoctorModel(
        doctorId: 'doc_5',
        email: 'doc5@clinic.com',
        fullName: 'Dr. Hoang Thi Be (Pediatrics)',
        phoneNumber: '0901000005',
        specialization: 'Pediatrics',
        qualification: 'Bachelor',
        experience: 3,
        consultationFee: 25.0,
        availableDays: ['Monday', 'Friday'],
        availableTimeSlots: ['14:00', '15:00'],
        rating: 4.2,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      // Chỉnh hình
      DoctorModel(
        doctorId: 'doc_6',
        email: 'doc6@clinic.com',
        fullName: 'Dr. Vu Van Xuong (Orthopedics)',
        phoneNumber: '0901000006',
        specialization: 'Orthopedics',
        qualification: 'Master',
        experience: 12,
        consultationFee: 60.0,
        availableDays: ['Thursday', 'Friday'],
        availableTimeSlots: ['10:00', '11:00'],
        rating: 4.8,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      // Đa khoa
      DoctorModel(
        doctorId: 'doc_7',
        email: 'doc7@clinic.com',
        fullName: 'Dr. Nguyen Da Khoa (General)',
        phoneNumber: '0901000007',
        specialization: 'General',
        qualification: 'Specialist II',
        experience: 18,
        consultationFee: 30.0,
        availableDays: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
        availableTimeSlots: ['08:00', '16:00'],
        rating: 4.6,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      DoctorModel(
        doctorId: 'doc_8',
        email: 'doc8@clinic.com',
        fullName: 'Dr. John Doe (General)',
        phoneNumber: '0901000008',
        specialization: 'General',
        qualification: 'Bachelor',
        experience: 2,
        consultationFee: 20.0,
        availableDays: ['Saturday'],
        availableTimeSlots: ['09:00', '10:00'],
        rating: 4.0,
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    for (var item in list) {
      batch.set(colRef.doc(item.doctorId), item.toMap());
    }
    await batch.commit();
    print("✅ Đã tạo 8 Doctors");
  }

  // --- 3. SEED 12 APPOINTMENTS (Lịch hẹn) ---
  Future<void> seedAppointments() async {
    final batch = _firestore.batch();
    final colRef = _firestore.collection('appointments');

    // Helper: Hàm tạo ngày (00:00:00)
    DateTime getDate(int daysFromNow) {
      final now = DateTime.now().add(Duration(days: daysFromNow));
      return DateTime(now.year, now.month, now.day);
    }

    List<AppointmentModel> list = [
      // --- LỊCH CỦA 'patient_test' (Để test màn hình My Appointments) ---

      // 1. Đã hoàn thành (Quá khứ)
      AppointmentModel(
        appointmentId: 'appt_1',
        patientId: 'patient_test',
        doctorId: 'doc_1',
        appointmentDate: getDate(-5), // Cách đây 5 ngày
        appointmentTime: '09:00',
        reason: 'Đau ngực nhẹ',
        status: 'completed',
        diagnosis: 'Rối loạn nhịp tim nhẹ',
        prescription: 'Thuốc điều hòa nhịp tim, uống sáng tối.',
        createdAt: getDate(-10),
      ),
      // 2. Đã hủy (Quá khứ)
      AppointmentModel(
        appointmentId: 'appt_2',
        patientId: 'patient_test',
        doctorId: 'doc_3',
        appointmentDate: getDate(-2),
        appointmentTime: '15:00',
        reason: 'Nổi mẩn đỏ',
        status: 'cancelled',
        createdAt: getDate(-5),
      ),
      // 3. Đã xác nhận (Tương lai - Ngày mai)
      AppointmentModel(
        appointmentId: 'appt_3',
        patientId: 'patient_test',
        doctorId: 'doc_2',
        appointmentDate: getDate(1),
        appointmentTime: '08:00',
        reason: 'Tái khám tim mạch',
        status: 'confirmed',
        createdAt: getDate(0),
      ),
      // 4. Mới đặt (Tương lai - Ngày kia)
      AppointmentModel(
        appointmentId: 'appt_4',
        patientId: 'patient_test',
        doctorId: 'doc_7',
        appointmentDate: getDate(2),
        appointmentTime: '16:00',
        reason: 'Khám sức khỏe tổng quát',
        status: 'scheduled',
        createdAt: getDate(0),
      ),
      // 5. Mới đặt (Tương lai xa)
      AppointmentModel(
        appointmentId: 'appt_5',
        patientId: 'patient_test',
        doctorId: 'doc_6',
        appointmentDate: getDate(5),
        appointmentTime: '10:00',
        reason: 'Đau khớp gối',
        status: 'scheduled',
        createdAt: getDate(0),
      ),

      // --- LỊCH CỦA CÁC BỆNH NHÂN KHÁC (Để test logic trùng lịch, v.v) ---

      // 6. Patient 2 - Completed
      AppointmentModel(
        appointmentId: 'appt_6',
        patientId: 'patient_2',
        doctorId: 'doc_4',
        appointmentDate: getDate(-1),
        appointmentTime: '08:00',
        reason: 'Con bị sốt',
        status: 'completed',
        diagnosis: 'Sốt siêu vi',
        prescription: 'Hạ sốt, Vitamin C',
        createdAt: getDate(-3),
      ),
      // 7. Patient 3 - Scheduled (Trùng giờ với appt_3 nhưng khác bác sĩ -> OK)
      AppointmentModel(
        appointmentId: 'appt_7',
        patientId: 'patient_3',
        doctorId: 'doc_4', // Bác sĩ khác
        appointmentDate: getDate(1),
        appointmentTime: '08:00',
        reason: 'Khám định kỳ',
        status: 'scheduled',
        createdAt: getDate(0),
      ),
      // 8. Patient 4 - Confirmed
      AppointmentModel(
        appointmentId: 'appt_8',
        patientId: 'patient_4',
        doctorId: 'doc_5',
        appointmentDate: getDate(3),
        appointmentTime: '14:00',
        reason: 'Tiêm vaccine',
        status: 'confirmed',
        createdAt: getDate(-1),
      ),
      // 9. Patient 5 - Scheduled
      AppointmentModel(
        appointmentId: 'appt_9',
        patientId: 'patient_5',
        doctorId: 'doc_1',
        appointmentDate: getDate(4),
        appointmentTime: '14:00',
        reason: 'Khó thở',
        status: 'scheduled',
        createdAt: getDate(0),
      ),
      // 10. Patient 2 - Cancelled
      AppointmentModel(
        appointmentId: 'appt_10',
        patientId: 'patient_2',
        doctorId: 'doc_8',
        appointmentDate: getDate(6),
        appointmentTime: '09:00',
        reason: 'Bận việc đột xuất',
        status: 'cancelled',
        createdAt: getDate(0),
      ),
      // 11. Patient 3 - Completed
      AppointmentModel(
        appointmentId: 'appt_11',
        patientId: 'patient_3',
        doctorId: 'doc_7',
        appointmentDate: getDate(-10),
        appointmentTime: '08:00',
        reason: 'Đau bụng',
        status: 'completed',
        diagnosis: 'Rối loạn tiêu hóa',
        prescription: 'Men tiêu hóa',
        createdAt: getDate(-15),
      ),
      // 12. Patient 4 - Scheduled
      AppointmentModel(
        appointmentId: 'appt_12',
        patientId: 'patient_4',
        doctorId: 'doc_4',
        appointmentDate: getDate(7),
        appointmentTime: '09:00',
        reason: 'Kiểm tra cân nặng',
        status: 'scheduled',
        createdAt: getDate(0),
      ),
    ];

    for (var item in list) {
      batch.set(colRef.doc(item.appointmentId), item.toMap());
    }
    await batch.commit();
    print("✅ Đã tạo 12 Appointments (Đủ trạng thái)");
  }
}