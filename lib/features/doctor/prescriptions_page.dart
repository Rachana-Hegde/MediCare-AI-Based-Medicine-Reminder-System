import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/doctor/add_medicine_template_page.dart';
import 'package:medicine_app/features/doctor/doctor_dashboard.dart';
import 'package:medicine_app/features/doctor/edit_medicine_template_page.dart';

import 'edit_prescription_page.dart';

class PrescriptionsPage extends StatelessWidget {
  const PrescriptionsPage({super.key});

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
          'Medicine Templates',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('medicine_templates')
            .where('doctorId', isEqualTo: _doctorId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(context);
          }

          final templates = snapshot.data!.docs;

          return Column(
            children: [
              // Header with template count
              _buildHeader(templates.length),

              // Template list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: templates.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = templates[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildTemplateCard(context, doc.id, data);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  // ================== HEADER ==================

  Widget _buildHeader(int templateCount) {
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
            child: Icon(Icons.library_books, color: _primaryNavy, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saved Templates',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$templateCount',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 24,
                  color: _primaryNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _successGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 16, color: _successGreen),
                const SizedBox(width: 6),
                Text(
                  'Active',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _successGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================== TEMPLATE CARD ==================

  Widget _buildTemplateCard(
    BuildContext context,
    String templateId,
    Map<String, dynamic> data,
  ) {
    final name = data['name'] ?? 'Unnamed Medicine';
    final dosage = data['dosage'] ?? 'No dosage';
    final times = data['times'] as List? ?? [];
    final createdAt = data['createdAt'] as Timestamp?;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                EditMedicineTemplatePage(templateId: templateId, data: data),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderGrey, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medicine icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _primaryNavy.withOpacity(0.15),
                      _primaryNavy.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _primaryNavy.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(Icons.medication, color: _primaryNavy, size: 28),
              ),
              const SizedBox(width: 16),

              // Template details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Medicine name
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),

                    // Dosage
                    Row(
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 16,
                          color: _textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dosage,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 15,
                              color: _textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Times
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: _textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: times.map((time) {
                              return _buildTimeChip(time.toString());
                            }).toList(),
                          ),
                        ),
                      ],
                    ),

                    if (createdAt != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: _textSecondary.withOpacity(0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Created ${_formatDate(createdAt.toDate())}',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              color: _textSecondary.withOpacity(0.8),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Edit button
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

  Widget _buildTimeChip(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _hospitalSlate.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _hospitalSlate.withOpacity(0.2), width: 1),
      ),
      child: Text(
        _formatTime(time),
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _hospitalSlate,
        ),
      ),
    );
  }

  // ================== FLOATING ACTION BUTTON ==================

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
            MaterialPageRoute(builder: (_) => const AddMedicineTemplatePage()),
          );
        },
        backgroundColor: _primaryNavy,
        child: Icon(Icons.add, size: 32, color: Colors.white),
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
            'Loading templates...',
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
              'Unable to load medicine templates.\nPlease try again later.',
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

  Widget _buildEmptyState(BuildContext context) {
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
                Icons.library_books_outlined,
                size: 56,
                color: _primaryNavy.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Templates Yet',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Create medicine templates for quick\nprescription writing.',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: _textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddMedicineTemplatePage(),
                    ),
                  );
                },
                icon: Icon(Icons.add, size: 24),
                label: Text(
                  'Create Template',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryNavy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================== HELPERS ==================

  String _formatTime(String time24) {
    try {
      final parts = time24.split(':');
      if (parts.length < 2) return time24;

      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$hour12:$minute $period';
    } catch (e) {
      return time24;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
  }
}
