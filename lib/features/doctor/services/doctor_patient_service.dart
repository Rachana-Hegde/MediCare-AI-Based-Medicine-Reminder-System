import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class DoctorPatientService {
  static final _db = FirebaseFirestore.instance;

  static Future<String> createPatient({
    required String doctorId,
    required String name,
    required int age,
    required String gender,
    required String email,
    required String phone,
    required String password,
  }) async {
    FirebaseApp? secondaryApp;

    try {
      // 1️⃣ Create Secondary Firebase App
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      // 2️⃣ Create patient Auth account (WITHOUT switching doctor)
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // 3️⃣ Create users record
      await _db.collection('users').doc(uid).set({
        'email': email,
        'role': 'patient',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4️⃣ Create patient profile
      await _db.collection('patients').doc(uid).set({
        'name': name,
        'age': age,
        'gender': gender,
        'email': email,
        'phone': phone,
        'doctorId': doctorId,
        'caregiverId': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 5️⃣ Cleanup
      await secondaryAuth.signOut();
      await secondaryApp.delete();

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Patient creation failed";
    } catch (e) {
      return "Something went wrong";
    }
  }
}
