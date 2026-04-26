import 'package:flutter/material.dart';
import 'package:medicine_app/features/doctor/doctor_dashboard.dart';
import 'package:medicine_app/features/doctor/doctor_home_page.dart';
import 'package:medicine_app/features/doctor/services/doctor_firestore_service.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';

import 'patient_details_page.dart';

class PatientsPage extends StatelessWidget {
  const PatientsPage({super.key});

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

  @override
  Widget build(BuildContext context) {
    final service = DoctorFirestoreService();

    return Scaffold(
      backgroundColor: _lightBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _primaryNavy,
        foregroundColor: Colors.white,
        title: Text(
          'My Patients',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        automaticallyImplyLeading: false,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   iconSize: 24,
        //   padding: const EdgeInsets.all(12),
        //   constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        //   onPressed: () => Navigator.push(
        //     context,
        //     MaterialPageRoute(builder: (context) => DoctorDashboardPage()),
        //   ),
        // ),
      ),
      body: StreamBuilder<List<PatientModel>>(
        stream: service.getMyPatients(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final patients = snapshot.data ?? [];

          if (patients.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              // Header with patient count
              _buildHeader(patients.length),

              // Patient list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: patients.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final patient = patients[index];
                    return _buildPatientCard(context, patient);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================== HEADER ==================

  Widget _buildHeader(int patientCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _borderGrey, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _primaryNavy.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.people, color: _primaryNavy, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Patients',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$patientCount',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 24,
                  color: _primaryNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================== PATIENT CARD ==================

  Widget _buildPatientCard(BuildContext context, PatientModel patient) {
    final bool hasCaregiver = patient.caregiverId.isNotEmpty;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PatientDetailsPage(patientId: patient.uid),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 96),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderGrey, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _primaryNavy.withOpacity(0.15),
                      _primaryNavy.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: _primaryNavy.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _getInitials(patient.name),
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _primaryNavy,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Patient Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      patient.name,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Details row
                    Row(
                      children: [
                        // Age
                        _buildInfoChip(
                          icon: Icons.cake_outlined,
                          label: '${patient.age} yrs',
                        ),
                        const SizedBox(width: 6),

                        // Gender
                        _buildInfoChip(
                          icon: Icons.person_outline,
                          label: patient.gender,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Caregiver status
                    Row(
                      children: [
                        Icon(
                          hasCaregiver
                              ? Icons.family_restroom
                              : Icons.person_add_outlined,
                          size: 14,
                          color: hasCaregiver ? _successGreen : _sunsetOrange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hasCaregiver ? 'Caregiver Assigned' : 'No Caregiver',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: hasCaregiver ? _successGreen : _sunsetOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow icon
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: _primaryNavy.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: _primaryNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _hospitalSlate.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _hospitalSlate.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: _hospitalSlate),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _hospitalSlate,
            ),
          ),
        ],
      ),
    );
  }

  // ================== STATES ==================

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(_primaryNavy),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading patients...',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: _textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _roseGold.withOpacity(0.3), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _roseGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(Icons.error_outline, size: 48, color: _roseGold),
            ),
            const SizedBox(height: 24),
            Text(
              'Something Went Wrong',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load patient list.\nPlease try again later.',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderGrey, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: _primaryNavy.withOpacity(0.08),
                borderRadius: BorderRadius.circular(48),
              ),
              child: Icon(
                Icons.people_outline,
                size: 56,
                color: _primaryNavy.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Patients Yet',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your patient list is empty.\nPatients will appear here once assigned.',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ================== HELPERS ==================

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts[0].substring(0, 1).toUpperCase();
    }

    return (parts[0].substring(0, 1) + parts[parts.length - 1].substring(0, 1))
        .toUpperCase();
  }
}
