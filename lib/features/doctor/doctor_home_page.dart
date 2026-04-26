import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/doctor/add_patient_page.dart';
import 'package:medicine_app/features/doctor/patient_details_page.dart';

class DoctorHomePage extends StatelessWidget {
  const DoctorHomePage({super.key});

  String get _doctorId => FirebaseAuth.instance.currentUser!.uid;

  // ================== PROFESSIONAL COLOR PALETTE ==================
  static const Color _primaryNavy = Color(0xFF1A237E);
  static const Color _hospitalSlate = Color(0xFF455A64);
  static const Color _sunsetOrange = Color(0xFFFF7043);
  static const Color _roseGold = Color(0xFFE57373);
  static const Color _backgroundGrey = Color(0xFFF8F9FA);
  static const Color _successGreen = Color(0xFF4CAF50);
  static const Color _textPrimary = Color(0xFF212121);
  static const Color _textSecondary = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    final todayStart = DateTime.now();
    final today = DateTime(todayStart.year, todayStart.month, todayStart.day);
    final tomorrow = today.add(const Duration(days: 1));

    return Scaffold(
      backgroundColor: _backgroundGrey,
      appBar: AppBar(
        title: Text(
          'MediCare+',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        backgroundColor: _primaryNavy,
        elevation: 0,
        toolbarHeight: 64,
      ),
      floatingActionButton: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryNavy, _hospitalSlate],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primaryNavy.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddPatientPage()),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: const Icon(
              Icons.person_add_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Text(
                'Overview',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 20),

              // Stats Grid
              Row(
                children: [
                  // 1️⃣ Total Patients
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: firestore
                          .collection('patients')
                          .where('doctorId', isEqualTo: _doctorId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.data?.docs.length ?? 0;
                        return _modernStatCard(
                          icon: Icons.people_rounded,
                          iconColor: _primaryNavy,
                          title: 'Total Patients',
                          value: count.toString(),
                          backgroundColor: Colors.white,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  // 2️⃣ Missed Doses Today
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: firestore
                          .collection('medicine_logs')
                          .where('doctorId', isEqualTo: _doctorId)
                          .where('status', isEqualTo: 'missed')
                          .where(
                            'scheduledTime',
                            isGreaterThanOrEqualTo: Timestamp.fromDate(today),
                          )
                          .where(
                            'scheduledTime',
                            isLessThan: Timestamp.fromDate(tomorrow),
                          )
                          .snapshots(),
                      builder: (context, snapshot) {
                        final missedToday = snapshot.data?.docs.length ?? 0;
                        return _modernStatCard(
                          icon: Icons.error_outline_rounded,
                          iconColor: _sunsetOrange,
                          title: 'Missed Today',
                          value: missedToday.toString(),
                          backgroundColor: Colors.white,
                          isUrgent: missedToday > 0,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3️⃣ Avg Adherence (Full Width)
              StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('medicine_logs')
                    .where('doctorId', isEqualTo: _doctorId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return _adherenceCard('—', 0);
                  }

                  int taken = 0;
                  int total = 0;

                  for (final doc in snapshot.data!.docs) {
                    final status = doc['status'];
                    if (status == 'taken' ||
                        status == 'missed' ||
                        status == 'delayed') {
                      total++;
                    }
                    if (status == 'taken') {
                      taken++;
                    }
                  }

                  final adherence = total == 0
                      ? 0
                      : ((taken / total) * 100).round();

                  return _adherenceCard('$adherence%', adherence);
                },
              ),

              const SizedBox(height: 32),

              // Alerts Section
              Row(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    color: _sunsetOrange,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Alerts',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _missedDoseAlerts(firestore, today, tomorrow),
            ],
          ),
        ),
      ),
    );
  }

  // ================== MODERN STAT CARD ==================
  Widget _modernStatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required Color backgroundColor,
    bool isUrgent = false,
  }) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent
              ? _sunsetOrange.withOpacity(0.3)
              : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Roboto Mono',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: isUrgent ? _sunsetOrange : _textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================== ADHERENCE CARD ==================
  Widget _adherenceCard(String value, int percentage) {
    Color progressColor;
    if (percentage >= 80) {
      progressColor = _successGreen;
    } else if (percentage >= 60) {
      progressColor = Colors.orange;
    } else {
      progressColor = _roseGold;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: progressColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.show_chart_rounded,
                        color: progressColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Average Adherence',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Roboto Mono',
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: progressColor,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================== MISSED DOSE ALERTS ==================
  Widget _missedDoseAlerts(
    FirebaseFirestore firestore,
    DateTime today,
    DateTime tomorrow,
  ) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection('medicine_logs')
          .where('doctorId', isEqualTo: _doctorId)
          .where('status', isEqualTo: 'missed')
          .where(
            'scheduledTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(today),
          )
          .where('scheduledTime', isLessThan: Timestamp.fromDate(tomorrow))
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(_primaryNavy),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _successGreen.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _successGreen.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: _successGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: _successGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'No missed doses today',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _successGreen.withOpacity(0.9),
                      letterSpacing: 0.2,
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

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _alertCard(
                context: context,
                patientId: patientId,
                medicineName: medicineName,
                scheduledTime: scheduledTime,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // ================== ALERT CARD ==================
  Widget _alertCard({
    required BuildContext context,
    required String patientId,
    required String medicineName,
    required DateTime scheduledTime,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _sunsetOrange.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: _sunsetOrange.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PatientDetailsPage(patientId: patientId),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Alert Icon
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: _sunsetOrange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.medication_rounded,
                    color: _sunsetOrange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _patientName(patientId),
                      const SizedBox(height: 4),
                      Text(
                        medicineName,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _textPrimary,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: _sunsetOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Missed at ${_formatTime(scheduledTime)}',
                            style: TextStyle(
                              fontFamily: 'Roboto Mono',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _sunsetOrange,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Arrow
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: _primaryNavy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: _primaryNavy,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================== PATIENT NAME WIDGET ==================
  Widget _patientName(String patientId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Text(
            'Patient',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final name = data['name'] ?? 'Patient';

        return Text(
          name,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
            letterSpacing: 0.2,
          ),
        );
      },
    );
  }

  // ================== TIME FORMATTER ==================
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }
}
