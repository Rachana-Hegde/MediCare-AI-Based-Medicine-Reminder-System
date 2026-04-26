import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SessionService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static Future<String?> getUserRole() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    final doc = await _db.collection("users").doc(user.uid).get();

    if (!doc.exists) return null;

    return doc["role"];
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }
}
