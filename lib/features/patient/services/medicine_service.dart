import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/patient/data/models/medicine_model.dart';

class MedicineService {
  final _firestore = FirebaseFirestore.instance;

  Future<List<MedicineModel>> getMedicines() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final snapshot = await _firestore
        .collection('medicines')
        .where('patientId', isEqualTo: uid)
        .get();

    return snapshot.docs
        .map((d) => MedicineModel.fromFirestore(d.id, d.data()))
        .toList();
  }

  Future<List<MedicineModel>> getTodayMedicines() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final now = DateTime.now();

    final snapshot = await _firestore
        .collection('medicines')
        .where('patientId', isEqualTo: uid)
        .where('isActive', isEqualTo: true)
        .get();

    final medicines = snapshot.docs
        .map((doc) => MedicineModel.fromFirestore(doc.id, doc.data()))
        .where((m) => !now.isBefore(m.startDate) && !now.isAfter(m.endDate))
        .toList();

    return medicines;
  }
}
