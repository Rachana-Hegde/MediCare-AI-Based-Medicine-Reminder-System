import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:medicine_app/features/doctor/add_prescription_page.dart';
import 'package:medicine_app/features/doctor/assign_caregiver_page.dart';
import 'package:medicine_app/features/doctor/edit_prescription_page.dart';
import 'package:medicine_app/features/doctor/services/doctor_firestore_service.dart';

import 'package:medicine_app/features/patient/data/models/medicine_model.dart';
import 'package:medicine_app/features/patient/data/models/medicine_log_model.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';

class PatientDetailsPage extends StatelessWidget {
  final String patientId;

  const PatientDetailsPage({super.key, required this.patientId});

  // Professional color palette
  static const Color _primaryNavy = Color(0xFF1A237E);
  static const Color _hospitalSlate = Color(0xFF455A64);
  static const Color _sunsetOrange = Color(0xFFFF7043);
  static const Color _roseGold = Color(0xFFE57373);
  static const Color _lightBackground = Color(0xFFF8F9FA);
  static const Color _borderGrey = Color(0xFFE0E0E0);
  static const Color _textPrimary = Color(0xFF212121);
  static const Color _textSecondary = Color(0xFF757575);
  static const Color _successGreen = Color(0xFF43A047);
  static const Color _warningAmber = Color(0xFFFFA726);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _primaryNavy,
        foregroundColor: Colors.white,
        title: Text(
          'Patient Details',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          iconSize: 24,
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1️⃣ Patient Info
            _sectionTitle('Patient Information'),
            const SizedBox(height: 16),
            _infoCard(),

            const SizedBox(height: 32),

            // 2️⃣ Prescribed Medicines
            _sectionTitle('Prescribed Medicines'),
            const SizedBox(height: 16),
            _medicineList(context),

            const SizedBox(height: 32),

            // 3️⃣ Adherence Timeline
            _sectionTitle('Adherence Timeline'),
            const SizedBox(height: 16),
            _adherenceTimeline(),

            const SizedBox(height: 32),

            // 4️⃣ Caregiver
            _sectionTitle('Caregiver Assignment'),
            const SizedBox(height: 16),
            _caregiverCard(context),

            const SizedBox(height: 40),

            // 5️⃣ Actions
            _actionButtons(context),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline, color: _roseGold),
                label: const Text(
                  'Delete Patient',
                  style: TextStyle(color: _roseGold),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _roseGold.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _confirmDelete(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient'),
        content: const Text(
          'This will permanently delete the patient account and all related data. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _roseGold),
            onPressed: () async {
              Navigator.pop(context);
              await _deletePatient(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ================== SECTION TITLE ==================
  Future<void> _deletePatient(BuildContext context) async {
    final firestore = FirebaseFirestore.instance;

    try {
      // Delete medicines
      final medicines = await firestore
          .collection('medicines')
          .where('patientId', isEqualTo: patientId)
          .get();

      for (final doc in medicines.docs) {
        await doc.reference.delete();
      }

      // Delete logs
      final logs = await firestore
          .collection('medicine_logs')
          .where('patientId', isEqualTo: patientId)
          .get();

      for (final doc in logs.docs) {
        await doc.reference.delete();
      }

      // Delete patient + user
      await firestore.collection('patients').doc(patientId).delete();
      await firestore.collection('users').doc(patientId).delete();

      if (!context.mounted) return;

      // ✅ Show snackbar FIRST
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Patient deleted successfully')),
      );

      // ✅ THEN navigate
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to delete patient')));
    }
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: _primaryNavy,
        letterSpacing: 0.3,
      ),
    );
  }

  // ================== PATIENT INFO ==================

  Widget _infoCard() {
    final firestore = FirebaseFirestore.instance;

    return StreamBuilder<DocumentSnapshot>(
      stream: firestore.collection('patients').doc(patientId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingCard('Loading patient information...');
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _errorCard('Patient not found');
        }

        final patient = PatientModel.fromFirestore(
          snapshot.data!.id,
          snapshot.data!.data() as Map<String, dynamic>,
        );

        final bool hasCaregiver = patient.caregiverId.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderGrey, width: 1),
          ),
          child: Column(
            children: [
              // Header with avatar
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _primaryNavy.withOpacity(0.05),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _primaryNavy.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: _primaryNavy.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: Icon(Icons.person, size: 32, color: _primaryNavy),
                    ),
                    const SizedBox(width: 16),
                    // Name and status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.name,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _successGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _successGreen.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: _successGreen,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Active Patient',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _successGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Patient details
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _infoRow(
                      icon: Icons.cake_outlined,
                      label: 'Age',
                      value: '${patient.age} years',
                    ),
                    const SizedBox(height: 16),
                    _infoRow(
                      icon: Icons.person_outline,
                      label: 'Gender',
                      value: patient.gender,
                    ),
                    const SizedBox(height: 16),
                    _infoRow(
                      icon: Icons.family_restroom,
                      label: 'Caregiver',
                      value: hasCaregiver ? 'Assigned' : 'Not Assigned',
                      valueColor: hasCaregiver ? _successGreen : _sunsetOrange,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _primaryNavy.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: _primaryNavy),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  color: valueColor ?? _textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================== MEDICINES ==================

  Widget _medicineList(BuildContext context) {
    final service = DoctorFirestoreService();

    return StreamBuilder<List<MedicineModel>>(
      stream: service.getPatientMedicines(patientId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingCard('Loading medicines...');
        }

        if (snapshot.hasError) {
          return _errorCard('Failed to load medicines');
        }

        final medicines = snapshot.data ?? [];

        if (medicines.isEmpty) {
          return _emptyCard(
            icon: Icons.medication_outlined,
            message: 'No medicines prescribed yet',
            subtitle: 'Tap "Add Medicine" to create a prescription',
          );
        }

        return Column(
          children: medicines.map((medicine) {
            return _medicineCard(context, medicine);
          }).toList(),
        );
      },
    );
  }

  Widget _medicineCard(BuildContext context, MedicineModel medicine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: medicine.isActive
              ? _primaryNavy.withOpacity(0.2)
              : _borderGrey,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditPrescriptionPage(medicine: medicine),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Medicine icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: medicine.isActive
                      ? _primaryNavy.withOpacity(0.1)
                      : _textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.medication,
                  color: medicine.isActive ? _primaryNavy : _textSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Medicine details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            medicine.name,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        if (!medicine.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _textSecondary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'PAUSED',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Dosage
                    Row(
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 14,
                          color: _textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          medicine.dosage,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            color: _textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Times
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: _textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            medicine.times
                                .map((t) => _formatTime(t))
                                .join(', '),
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 14,
                              color: _textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Edit icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _primaryNavy.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.edit, size: 20, color: _primaryNavy),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================== ADHERENCE ==================

  Widget _adherenceTimeline() {
    final service = DoctorFirestoreService();

    return StreamBuilder<List<MedicineLogModel>>(
      stream: service.getPatientLogs(patientId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingCard('Loading adherence data...');
        }

        if (snapshot.hasError) {
          return _errorCard('Failed to load adherence logs');
        }

        final logs = snapshot.data ?? [];

        if (logs.isEmpty) {
          return _emptyCard(
            icon: Icons.timeline,
            message: 'No adherence data available',
            subtitle: 'Logs will appear as patient takes medicines',
          );
        }

        // Sort logs by scheduled time (most recent first)
        final sortedLogs = List<MedicineLogModel>.from(logs)
          ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderGrey, width: 1),
          ),
          child: Column(
            children: [
              // Header with stats
              _adherenceHeader(logs),

              // Divider
              Divider(height: 1, color: _borderGrey),

              // Timeline entries
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: sortedLogs.length > 5 ? 5 : sortedLogs.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: _borderGrey, indent: 76),
                itemBuilder: (context, index) {
                  return _adherenceLogItem(sortedLogs[index]);
                },
              ),

              if (sortedLogs.length > 5)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Showing recent 5 of ${sortedLogs.length} logs',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      color: _textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _adherenceHeader(List<MedicineLogModel> logs) {
    final taken = logs.where((l) => l.status == 'taken').length;
    final delayed = logs.where((l) => l.status == 'delayed').length;
    final missed = logs.where((l) => l.status == 'missed').length;
    final total = logs.length;
    final adherenceRate = total > 0
        ? ((taken / total) * 100).toStringAsFixed(0)
        : '0';

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Adherence rate
          Expanded(
            child: _statItem(
              label: 'Adherence',
              value: '$adherenceRate%',
              color: _successGreen,
            ),
          ),
          Container(width: 1, height: 40, color: _borderGrey),
          Expanded(
            child: _statItem(
              label: 'Taken',
              value: '$taken',
              color: _successGreen,
            ),
          ),
          Container(width: 1, height: 40, color: _borderGrey),
          Expanded(
            child: _statItem(
              label: 'Delayed',
              value: '$delayed',
              color: _warningAmber,
            ),
          ),
          Container(width: 1, height: 40, color: _borderGrey),
          Expanded(
            child: _statItem(
              label: 'Missed',
              value: '$missed',
              color: _roseGold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _adherenceLogItem(MedicineLogModel log) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Status icon
          _statusIcon(log.status),
          const SizedBox(width: 8),

          // Medicine details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.medicineName,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(Icons.schedule, size: 14, color: _textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'Due: ${_formatDateTime(log.scheduledTime)}',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 12,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),

                if (log.takenTime != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 12,
                        color: _successGreen,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Taken: ${_formatDateTime(log.takenTime!)}',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 12,
                          color: _successGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Status chip
          _statusChip(log.status),
        ],
      ),
    );
  }

  // ================== CAREGIVER ==================

  Widget _caregiverCard(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingCard('Loading caregiver info...');
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _errorCard('Failed to load caregiver information');
        }

        final patient = PatientModel.fromFirestore(
          snapshot.data!.id,
          snapshot.data!.data() as Map<String, dynamic>,
        );

        final bool hasCaregiver = patient.caregiverId.isNotEmpty;

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasCaregiver
                  ? _successGreen.withOpacity(0.3)
                  : _sunsetOrange.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: hasCaregiver
                      ? _successGreen.withOpacity(0.1)
                      : _sunsetOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  hasCaregiver ? Icons.people : Icons.person_add_outlined,
                  color: hasCaregiver ? _successGreen : _sunsetOrange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Caregiver Status',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 14,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasCaregiver ? 'Assigned' : 'Not Assigned',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 12,
                        color: hasCaregiver ? _successGreen : _sunsetOrange,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              // Action button
              if (!hasCaregiver)
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AssignCaregiverPage(patientId: patientId),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _sunsetOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: Text(
                      'Assign',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ================== ACTIONS ==================

  Widget _actionButtons(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        icon: Icon(Icons.add, size: 24),
        label: Text(
          'Add Medicine',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddPrescriptionPage(patientId: patientId),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  // ================== HELPERS ==================

  Widget _statusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'taken':
        color = _successGreen;
        label = 'TAKEN';
        break;
      case 'delayed':
        color = _warningAmber;
        label = 'DELAYED';
        break;
      case 'missed':
        color = _roseGold;
        label = 'MISSED';
        break;
      default:
        color = _textSecondary;
        label = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _statusIcon(String status) {
    Color color;
    IconData icon;

    switch (status) {
      case 'taken':
        color = _successGreen;
        icon = Icons.check_circle;
        break;
      case 'delayed':
        color = _warningAmber;
        icon = Icons.schedule;
        break;
      case 'missed':
        color = _roseGold;
        icon = Icons.cancel;
        break;
      default:
        color = _textSecondary;
        icon = Icons.help_outline;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');

    return '${months[dt.month - 1]} ${dt.day}, $hour:$minute $period';
  }

  String _formatTime(String time24) {
    final parts = time24.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:$minute $period';
  }

  // ================== UI STATES ==================

  Widget _loadingCard(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_primaryNavy),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _roseGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _roseGold.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: _roseGold, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _roseGold,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String message,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 32, color: _textSecondary),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              color: _textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
