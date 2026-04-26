import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/patient/data/models/medicine_log_model.dart';
import 'package:medicine_app/features/patient/data/models/medicine_model.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';

class DoctorFirestoreService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _doctorId => _auth.currentUser!.uid;

  /// Stream of patients assigned to this doctor
  Stream<List<PatientModel>> getMyPatients() {
    return _firestore
        .collection('patients')
        .where('doctorId', isEqualTo: _doctorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PatientModel.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  Stream<List<MedicineModel>> getPatientMedicines(String patientId) {
    return _firestore
        .collection('medicines')
        .where('patientId', isEqualTo: patientId)
        .where('doctorId', isEqualTo: _doctorId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MedicineModel.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  Stream<List<MedicineLogModel>> getPatientLogs(String patientId) {
    return _firestore
        .collection('medicine_logs')
        .where('patientId', isEqualTo: patientId)
        .where('doctorId', isEqualTo: _doctorId)
        .orderBy('scheduledTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MedicineLogModel.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  Future<void> addPrescription({
    required String patientId,
    required String name,
    required String dosage,
    required List<String> times,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await _firestore.collection('medicines').add({
      'patientId': patientId,
      'doctorId': _doctorId,
      'name': name,
      'dosage': dosage,
      'times': times,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'isActive': true,
      'createdAt': Timestamp.now(),
    });
  }
}
