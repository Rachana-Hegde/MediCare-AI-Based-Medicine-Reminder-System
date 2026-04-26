import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';

class PatientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Ensure patient doc exists (first login)
  Future<void> ensurePatientExists(String uid) async {
    final ref = _firestore.collection('patients').doc(uid);
    final snap = await ref.get();

    if (snap.exists) return;

    final patient = PatientModel(
      uid: uid,
      name: '',
      age: 0,
      gender: '',
      caregiverId: '',
      createdAt: DateTime.now(),
      doctorId: '',
      email: '',
      phone: '',
    );

    await ref.set(patient.toFirestore());
  }

  /// Fetch patient data for dashboard
  Future<PatientModel> getCurrentPatient() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await _firestore.collection('patients').doc(uid).get();
    if (!doc.exists) {
      throw Exception("Patient data not found");
    }

    return PatientModel.fromFirestore(uid, doc.data()!);
  }
}
