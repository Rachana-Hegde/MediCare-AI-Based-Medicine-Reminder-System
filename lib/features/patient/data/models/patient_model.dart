import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String uid; // auth uid
  final String name;
  final int age;
  final String gender;
  final String email;
  final String phone; // 🔥 NEW
  final String doctorId;
  final String caregiverId;
  final DateTime createdAt;

  PatientModel({
    required this.uid,
    required this.name,
    required this.age,
    required this.gender,
    required this.email,
    required this.phone, // 🔥
    required this.doctorId,
    required this.caregiverId,
    required this.createdAt,
  });

  factory PatientModel.fromFirestore(String uid, Map<String, dynamic> data) {
    return PatientModel(
      uid: uid,
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '', // 🔥 backward-safe
      doctorId: data['doctorId'] ?? '',
      caregiverId: data['caregiverId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'email': email,
      'phone': phone, // 🔥
      'doctorId': doctorId,
      'caregiverId': caregiverId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
