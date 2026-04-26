import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/doctor/add_caregiver_page.dart';

class AssignCaregiverPage extends StatelessWidget {
  final String patientId;

  const AssignCaregiverPage({super.key, required this.patientId});

  String get _doctorId => FirebaseAuth.instance.currentUser!.uid;

  static const Color _primaryNavy = Color(0xFF1A237E);
  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      floatingActionButton: _buildFloatingActionButton(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assign Caregiver',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Caregiver',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a caregiver to assign to this patient',
              style: TextStyle(
                fontSize: 16,
                color: const Color(0xFF455A64).withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 24),

            // ================= CAREGIVER LIST =================
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('caregivers')
                    .where('doctorId', isEqualTo: _doctorId)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('No caregivers created yet'),
                    );
                  }

                  final caregivers = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: caregivers.length,
                    itemBuilder: (context, index) {
                      final doc = caregivers[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final caregiverId = doc.id;
                      final name = data['name'] ?? 'Caregiver';
                      final email = data['email'] ?? '';

                      return _caregiverCard(
                        context,
                        caregiverId: caregiverId,
                        name: name,
                        email: email,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _buildFloatingActionButton(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _primaryNavy.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCaregiverPage()),
          );
        },
        backgroundColor: _primaryNavy,
        child: Icon(Icons.add, size: 32, color: Colors.white),
      ),
    );
  }

  Widget _caregiverCard(
    BuildContext context, {
    required String caregiverId,
    required String name,
    required String email,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A237E).withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF1A237E).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.person_outline,
                color: Color(0xFF1A237E),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                      color: Color(0xFF1A237E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 15,
                      color: const Color(0xFF455A64).withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  await _assignCaregiver(context, caregiverId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Assign',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ASSIGN LOGIC =================

  Future<void> _assignCaregiver(
    BuildContext context,
    String caregiverId,
  ) async {
    await FirebaseFirestore.instance
        .collection('patients')
        .doc(patientId)
        .update({'caregiverId': caregiverId});

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Caregiver assigned')));

    Navigator.pop(context);
  }
}
