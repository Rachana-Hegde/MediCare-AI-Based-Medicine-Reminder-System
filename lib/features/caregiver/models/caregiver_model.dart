import 'package:cloud_firestore/cloud_firestore.dart';

class CaregiverModel {
  final String uid; // SAME as Firebase Auth UID
  final String name;
  final String email;
  final String phone;
  final String doctorId; // Doctor who created this caregiver
  final DateTime createdAt;

  CaregiverModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.doctorId,
    required this.createdAt,
  });

  factory CaregiverModel.fromFirestore(String uid, Map<String, dynamic> data) {
    return CaregiverModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      doctorId: data['doctorId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'doctorId': doctorId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
