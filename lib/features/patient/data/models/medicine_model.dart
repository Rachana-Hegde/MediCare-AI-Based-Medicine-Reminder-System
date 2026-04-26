import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineModel {
  final String id;

  final String patientId; // patient UID
  final String doctorId; // 🔥 NEW

  final String name;
  final String dosage;
  final List<String> times;

  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  MedicineModel({
    required this.id,
    required this.patientId,
    required this.doctorId, // 🔥
    required this.name,
    required this.dosage,
    required this.times,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory MedicineModel.fromFirestore(String id, Map<String, dynamic> data) {
    return MedicineModel(
      id: id,
      patientId: data['patientId'],
      doctorId: data['doctorId'] ?? '', // 🔥 backward-safe
      name: data['name'],
      dosage: data['dosage'],
      times: List<String>.from(data['times']),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId, // 🔥
      'name': name,
      'dosage': dosage,
      'times': times,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': isActive,
      'createdAt': Timestamp.now(),
    };
  }
}
