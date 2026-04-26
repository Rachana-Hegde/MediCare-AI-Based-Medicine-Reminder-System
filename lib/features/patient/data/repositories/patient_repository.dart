import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';

class PatientRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Ensures patient document exists for logged-in user
  Future<PatientModel> ensurePatientExists({
    required String uid,
    required String email,
  }) async {
    final patientRef = _firestore.collection('patients').doc(uid);
    final snapshot = await patientRef.get();

    // ✅ If patient already exists → just return it
    if (snapshot.exists) {
      return PatientModel.fromFirestore(uid, snapshot.data()!);
    }

    // 🆕 First login → create patient doc
    final newPatient = PatientModel(
      uid: uid,
      name: "", // can be updated later
      age: 0,
      gender: "",
      caregiverId: "",
      createdAt: DateTime.now(),
      doctorId: '',
      email: '',
      phone: '',
    );

    await patientRef.set(newPatient.toFirestore());

    return newPatient;
  }
}
