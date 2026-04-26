import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineLogModel {
  final String id;

  final String patientId;
  final String doctorId; // 🔥 NEW
  final String medicineId;
  final String medicineName;

  final DateTime scheduledTime;
  final DateTime date;
  final String status;
  final DateTime? takenTime;

  MedicineLogModel({
    required this.id,
    required this.patientId,
    required this.doctorId, // 🔥
    required this.medicineId,
    required this.medicineName,
    required this.scheduledTime,
    required this.date,
    required this.status,
    this.takenTime,
  });

  factory MedicineLogModel.fromFirestore(String id, Map<String, dynamic> data) {
    return MedicineLogModel(
      id: id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '', // 🔥 safe fallback
      medicineId: data['medicineId'] ?? '',
      medicineName: data['medicineName'] ?? 'Unknown Medicine',
      scheduledTime: (data['scheduledTime'] as Timestamp).toDate(),
      date: (data['date'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      takenTime: data['takenTime'] != null
          ? (data['takenTime'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId, // 🔥
      'medicineId': medicineId,
      'medicineName': medicineName,
      'scheduledTime': scheduledTime,
      'date': date,
      'status': status,
      'takenTime': takenTime,
      'createdAt': Timestamp.now(),
    };
  }
}
