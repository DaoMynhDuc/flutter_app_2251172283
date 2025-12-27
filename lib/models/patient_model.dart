import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String patientId;
  final String email;
  final String fullName;
  final String phoneNumber;
  final DateTime dateOfBirth;
  final String gender;
  final String address;
  final String? bloodType; // Nullable
  final List<String> allergies; // Array
  final String emergencyContact;
  final DateTime createdAt;

  PatientModel({
    required this.patientId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    this.bloodType,
    required this.allergies,
    required this.emergencyContact,
    required this.createdAt,
  });

  // Chuyển từ Object sang Map để lưu lên Firestore
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth), // DateTime -> Timestamp
      'gender': gender,
      'address': address,
      'bloodType': bloodType,
      'allergies': allergies,
      'emergencyContact': emergencyContact,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Chuyển từ Firestore Document sang Object
  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    return PatientModel(
      patientId: id,
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      // Timestamp -> DateTime
      dateOfBirth: (map['dateOfBirth'] as Timestamp).toDate(),
      gender: map['gender'] ?? 'other',
      address: map['address'] ?? '',
      bloodType: map['bloodType'],
      // Xử lý mảng an toàn
      allergies: List<String>.from(map['allergies'] ?? []),
      emergencyContact: map['emergencyContact'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}