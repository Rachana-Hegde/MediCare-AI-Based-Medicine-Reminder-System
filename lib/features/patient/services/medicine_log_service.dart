import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/patient/data/models/medicine_log_model.dart';
import 'package:medicine_app/features/patient/data/models/medicine_model.dart';

class MedicineLogService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Creates a unique log ID per medicine + time + user
  String _logId(String medId, DateTime time) {
    final date =
        "${time.year}-${time.month}-${time.day}_${time.hour}-${time.minute}";
    return "${_auth.currentUser!.uid}_$medId$date";
  }

  Future<MedicineLogModel?> getLog({
    required MedicineModel medicine,
    required DateTime scheduledTime,
  }) async {
    final id = _logId(medicine.id, scheduledTime);

    final doc = await _db.collection("medicine_logs").doc(id).get();

    if (!doc.exists) return null;
    return MedicineLogModel.fromFirestore(doc.id, doc.data()!);
  }

  /// CREATE / MERGE a medicine log
  Future<void> createLog({
    required MedicineModel medicine,
    required DateTime scheduledTime,
  }) async {
    final uid = _auth.currentUser!.uid;
    final id = _logId(medicine.id, scheduledTime);

    await _db.collection("medicine_logs").doc(id).set({
      "patientId": uid,
      "doctorId": medicine.doctorId,
      "medicineId": medicine.id,
      "medicineName": medicine.name, // ✅ REQUIRED FOR UI
      "scheduledTime": scheduledTime,
      "date": DateTime.now(),
      "status": "pending",
      "takenTime": null,
    }, SetOptions(merge: true));
  }

  /// FETCH today's missed doses (auto disappears next day)
  Future<List<MedicineLogModel>> getTodayMissedLogs() async {
    final uid = _auth.currentUser!.uid;

    final startOfDay = DateTime.now().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
    );

    final snapshot = await _db
        .collection("medicine_logs")
        .where("patientId", isEqualTo: uid)
        .where("status", isEqualTo: "missed")
        .where("scheduledTime", isGreaterThanOrEqualTo: startOfDay)
        .get();

    return snapshot.docs
        .map((doc) => MedicineLogModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// MARK dose as TAKEN
  Future<void> markTaken({
    required MedicineModel medicine,
    required DateTime scheduledTime,
  }) async {
    final id = _logId(medicine.id, scheduledTime);

    await _db.collection("medicine_logs").doc(id).update({
      "status": "taken",
      "takenTime": DateTime.now(),
    });
  }

  /// MARK dose as MISSED
  Future<void> markMissed({
    required MedicineModel medicine,
    required DateTime scheduledTime,
  }) async {
    final id = _logId(medicine.id, scheduledTime);

    await _db.collection("medicine_logs").doc(id).update({"status": "missed"});
  }
}
