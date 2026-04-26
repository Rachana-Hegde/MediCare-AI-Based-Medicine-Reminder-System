import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // REGISTER
  static Future<String> register({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _db.collection("users").doc(cred.user!.uid).set({
        "email": email,
        "role": role,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Registration failed";
    }
  }

  // LOGIN
  static Future<String> login({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doc = await _db.collection("users").doc(cred.user!.uid).get();

      if (!doc.exists) {
        return "User record not found";
      }

      if (doc["role"] != role) {
        await _auth.signOut();
        return "Wrong role selected";
      }

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Login failed";
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }
}
