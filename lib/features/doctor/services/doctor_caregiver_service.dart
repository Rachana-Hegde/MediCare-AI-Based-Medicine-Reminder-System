import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorCaregiverService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Creates a caregiver account + profile
  static Future<String> createCaregiver({
    required String doctorId,
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      // 1️⃣ Create Firebase Auth account
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // 2️⃣ Create users collection entry
      await _db.collection('users').doc(uid).set({
        'email': email,
        'role': 'caregiver',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3️⃣ Create caregivers profile
      await _db.collection('caregivers').doc(uid).set({
        'name': name,
        'email': email,
        'phone': phone,
        'doctorId': doctorId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return 'success';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Failed to create caregiver';
    } catch (e) {
      return 'Something went wrong';
    }
  }
}
