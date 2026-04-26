import 'dart:io';
import 'dart:typed_data';

import 'package:medicine_app/core/utils/adherence_report_pdf.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String? _selectedPatientId;
  String? _selectedPatientName;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isGenerating = false;

  String get _doctorId => FirebaseAuth.instance.currentUser!.uid;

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
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: _lightBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _primaryNavy,
        foregroundColor: Colors.white,
        title: Text(
          'Reports',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            _buildHeader(),
            const SizedBox(height: 24),

            // Report configuration card
            _buildConfigurationCard(firestore),

            const SizedBox(height: 32),

            // Generate button
            _buildGenerateButton(),

            const SizedBox(height: 24),

            // Info card
            // _buildInfoCard(),
          ],
        ),
      ),
    );
  }

  // ================== HEADER ==================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.assessment, color: _primaryNavy, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adherence Reports',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _primaryNavy,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Generate detailed patient adherence reports',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ================== CONFIGURATION CARD ==================

  Widget _buildConfigurationCard(FirebaseFirestore firestore) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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
                Icon(Icons.settings, color: _primaryNavy, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Report Configuration',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primaryNavy,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Patient Selector
                Text(
                  'Select Patient',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot>(
                  stream: firestore
                      .collection('patients')
                      .where('doctorId', isEqualTo: _doctorId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return _buildLoadingDropdown();
                    }

                    if (snapshot.data!.docs.isEmpty) {
                      return _buildEmptyDropdown();
                    }

                    return _buildPatientDropdown(snapshot.data!.docs);
                  },
                ),

                const SizedBox(height: 24),

                // Date Range Section
                Text(
                  'Date Range',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                // From Date
                _buildDatePicker(
                  label: 'From Date',
                  value: _fromDate,
                  icon: Icons.calendar_today,
                  onTap: () => _pickDate(isFrom: true),
                ),

                const SizedBox(height: 12),

                // To Date
                _buildDatePicker(
                  label: 'To Date',
                  value: _toDate,
                  icon: Icons.event,
                  onTap: () => _pickDate(isFrom: false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientDropdown(List<QueryDocumentSnapshot> docs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _primaryNavy.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.person, color: _primaryNavy, size: 20),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          hintText: 'Choose a patient',
          hintStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            color: _textSecondary.withOpacity(0.6),
          ),
        ),
        value: _selectedPatientId,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          color: _textPrimary,
        ),
        dropdownColor: Colors.white,
        items: docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return DropdownMenuItem(
            value: doc.id,
            child: Text(
              data['name'] ?? 'Unknown Patient',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _textPrimary,
              ),
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedPatientId = value;
            final selectedDoc = docs.firstWhere((doc) => doc.id == value);
            final data = selectedDoc.data() as Map<String, dynamic>;
            _selectedPatientName = data['name'];
          });
        },
      ),
    );
  }

  Widget _buildLoadingDropdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_primaryNavy),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Loading patients...',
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

  Widget _buildEmptyDropdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _sunsetOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _sunsetOrange.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: _sunsetOrange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No patients assigned yet',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _sunsetOrange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _borderGrey, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: _primaryNavy, size: 20),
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
                  const SizedBox(height: 4),
                  Text(
                    value == null ? 'Select date' : _formatDate(value),
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 16,
                      color: value == null ? _textSecondary : _textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: _textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // ================== GENERATE BUTTON ==================

  Widget _buildGenerateButton() {
    final bool isComplete =
        _selectedPatientId != null && _fromDate != null && _toDate != null;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: isComplete && !_isGenerating ? _downloadReport : null,
        icon: _isGenerating
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Icon(Icons.picture_as_pdf, size: 24),
        label: Text(
          _isGenerating ? 'Generating Report...' : 'Generate PDF Report',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isComplete ? _primaryNavy : _textSecondary,
          foregroundColor: Colors.white,
          elevation: 0,
          disabledBackgroundColor: _textSecondary.withOpacity(0.5),
          disabledForegroundColor: Colors.white.withOpacity(0.7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  // ================== INFO CARD ==================

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _successGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _successGreen.withOpacity(0.2), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _successGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.info_outline, color: _successGreen, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Details',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _successGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The PDF report will include:\n'
                  '• Patient and doctor information\n'
                  '• Complete medication log for the selected period\n'
                  '• Adherence statistics and status\n'
                  '• Detailed timeline of taken/missed doses',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    color: _textPrimary,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================== LOGIC (UNCHANGED) ==================

  Future<void> _downloadReport() async {
    if (_selectedPatientId == null || _fromDate == null || _toDate == null) {
      _showSnack('Please complete all fields', isError: true);
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final firestore = FirebaseFirestore.instance;

      final endOfDay = DateTime(
        _toDate!.year,
        _toDate!.month,
        _toDate!.day,
        23,
        59,
        59,
      );

      // 1️⃣ Fetch logs
      final snapshot = await firestore
          .collection('medicine_logs')
          .where('doctorId', isEqualTo: _doctorId)
          .where('patientId', isEqualTo: _selectedPatientId)
          .where(
            'scheduledTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(_fromDate!),
          )
          .where(
            'scheduledTime',
            isLessThanOrEqualTo: Timestamp.fromDate(endOfDay),
          )
          .get();

      if (snapshot.docs.isEmpty) {
        _showSnack('No data found for selected range', isError: true);
        setState(() => _isGenerating = false);
        return;
      }

      // 2️⃣ Fetch patient details
      final patientSnap = await firestore
          .collection('patients')
          .doc(_selectedPatientId)
          .get();

      final patientData = patientSnap.data() ?? {};
      patientData['id'] = patientSnap.id;

      // 3️⃣ Fetch doctor details
      final doctorSnap = await firestore
          .collection('users')
          .doc(_doctorId)
          .get();

      final doctorData = doctorSnap.data() ?? {'name': 'Doctor', 'email': ''};

      // 4️⃣ Prepare logs for PDF
      final logs = snapshot.docs.map((doc) {
        final d = doc.data();
        return {
          'medicineName': d['medicineName'] ?? '',
          'scheduledTime': _formatDateTime(
            (d['scheduledTime'] as Timestamp).toDate(),
          ),
          'takenTime': d['takenTime'] != null
              ? _formatDateTime((d['takenTime'] as Timestamp).toDate())
              : null,
          'status': d['status'] ?? '',
        };
      }).toList();

      // 5️⃣ Generate PDF bytes
      final pdfBytes = await AdherenceReportPdf.generate(
        patient: patientData,
        doctor: doctorData,
        logs: logs,
        fromDate: _fromDate!,
        toDate: _toDate!,
      );

      // 6️⃣ Save file
      final Directory? dir = Platform.isAndroid
          ? await getExternalStorageDirectory()
          : await getApplicationDocumentsDirectory();

      if (dir == null) {
        _showSnack('Storage not available', isError: true);
        setState(() => _isGenerating = false);
        return;
      }

      final file = File(
        '${dir.path}/adherence_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      await file.writeAsBytes(pdfBytes);

      // 7️⃣ Auto open
      await OpenFilex.open(file.path);

      _showSnack('PDF report generated successfully', isError: false);
    } catch (e) {
      _showSnack('Error generating report: $e', isError: true);
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _primaryNavy,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                msg,
                style: TextStyle(fontFamily: 'Roboto', fontSize: 16),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? _roseGold : _successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
