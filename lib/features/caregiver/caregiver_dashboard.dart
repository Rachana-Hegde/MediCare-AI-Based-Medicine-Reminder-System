import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/auth/pages/role_selection_page.dart';
import 'package:medicine_app/features/caregiver/caregiver_patients_details_page.dart';
import 'package:medicine_app/features/caregiver/caregiver_profile_page.dart';
import 'package:url_launcher/url_launcher.dart';

import 'my_patients_page.dart';

class CaregiverDashboardPage extends StatelessWidget {
  const CaregiverDashboardPage({super.key});

  String get _caregiverId => FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'MediCare+',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 126, 229, 115).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.person,
                color: Color.fromARGB(255, 62, 231, 115),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CaregiverProfilePage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= STATS =================
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: 'My Patients',
                    icon: Icons.people_rounded,
                    color: const Color(0xFF4FC3F2),
                    stream: firestore
                        .collection('patients')
                        .where('caregiverId', isEqualTo: _caregiverId)
                        .snapshots(),
                    countBuilder: (snapshot) => snapshot.data?.docs.length ?? 0,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard(
                    title: 'Missed Today',
                    icon: Icons.warning_rounded,
                    color: const Color(0xFFE57373),
                    stream: firestore
                        .collection('medicine_logs')
                        .where('status', isEqualTo: 'missed')
                        .where(
                          'scheduledTime',
                          isGreaterThanOrEqualTo: Timestamp.fromDate(
                            todayStart,
                          ),
                        )
                        .where(
                          'scheduledTime',
                          isLessThan: Timestamp.fromDate(todayEnd),
                        )
                        .snapshots(),
                    countBuilder: (snapshot) => snapshot.data?.docs.length ?? 0,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // ================= ALERTS HEADER =================
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE57373).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Color(0xFFE57373),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Missed Dose Alerts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _missedDoseAlerts(firestore, todayStart, todayEnd),

            const SizedBox(height: 32),

            // ================= ACTION =================
            Container(
              width: double.infinity,
              height: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF81C784), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF81C784).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.people_outline_rounded, size: 24),
                label: const Text(
                  'My Patients',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyPatientsPage()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================== STAT CARD ==================

  Widget _statCard({
    required String title,
    required IconData icon,
    required Color color,
    required Stream<QuerySnapshot> stream,
    required int Function(AsyncSnapshot<QuerySnapshot>) countBuilder,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot>(
          stream: stream,
          builder: (context, snapshot) {
            final count = countBuilder(snapshot);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ================== MISSED ALERTS ==================

  Widget _missedDoseAlerts(
    FirebaseFirestore firestore,
    DateTime todayStart,
    DateTime todayEnd,
  ) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection('medicine_logs')
          .where('status', isEqualTo: 'missed')
          .where(
            'scheduledTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
          )
          .where('scheduledTime', isLessThan: Timestamp.fromDate(todayEnd))
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const CircularProgressIndicator(
                  color: Color(0xFF4FC3F2),
                  strokeWidth: 3,
                ),
                const SizedBox(width: 16),
                Text(
                  'Checking missed doses...',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF81C784).withOpacity(0.1),
                  const Color(0xFF81C784).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: const Color(0xFF81C784).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF81C784).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF81C784),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'No missed doses today',
                    style: TextStyle(
                      color: Color(0xFF81C784),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final logs = snapshot.data!.docs;

        return Column(
          children: logs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final patientId = data['patientId'];
            final medicineName = data['medicineName'];
            final scheduledTime = (data['scheduledTime'] as Timestamp).toDate();

            return FutureBuilder<DocumentSnapshot>(
              future: firestore.collection('patients').doc(patientId).get(),
              builder: (context, patientSnap) {
                if (!patientSnap.hasData || !patientSnap.data!.exists) {
                  return const SizedBox.shrink();
                }

                final patient =
                    patientSnap.data!.data() as Map<String, dynamic>;

                final name = patient['name'] ?? 'Patient';
                final phone = patient['phone'] ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFE57373).withOpacity(0.15),
                        const Color(0xFFE57373).withOpacity(0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFFE57373).withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE57373).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.medication_rounded,
                        color: Color(0xFFE57373),
                        size: 24,
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2C3E50),
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE57373).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            medicineName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE57373),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: Color(0xFFE57373),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Missed at ${_formatTime(scheduledTime)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF81C784).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.call_rounded,
                          color: Color(0xFF81C784),
                        ),
                        onPressed: phone.isEmpty
                            ? null
                            : () => _callPatient(phone),
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }

  // ================== HELPERS ==================

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _callPatient(String phone) async {
    final uri = Uri.parse('tel:$phone');

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
