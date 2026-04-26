import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_app/features/patient/data/models/medicine_model.dart';

class EditPrescriptionPage extends StatefulWidget {
  final MedicineModel medicine;

  const EditPrescriptionPage({super.key, required this.medicine});

  @override
  State<EditPrescriptionPage> createState() => _EditPrescriptionPageState();
}

class _EditPrescriptionPageState extends State<EditPrescriptionPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _dosageCtrl;
  late List<String> _times;
  late DateTime _endDate;
  late bool _isActive;

  // Professional color palette
  static const Color _primaryNavy = Color(0xFF1A237E);
  static const Color _hospitalSlate = Color(0xFF455A64);
  static const Color _sunsetOrange = Color(0xFFFF7043);
  static const Color _roseGold = Color(0xFFE57373);
  static const Color _lightBackground = Color(0xFFF8F9FA);
  static const Color _borderGrey = Color(0xFFE0E0E0);
  static const Color _textPrimary = Color(0xFF212121);
  static const Color _textSecondary = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _dosageCtrl = TextEditingController(text: widget.medicine.dosage);
    _times = List<String>.from(widget.medicine.times);
    _endDate = widget.medicine.endDate;
    _isActive = widget.medicine.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _primaryNavy,
        foregroundColor: Colors.white,
        title: Text(
          'Edit Prescription',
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              _buildSectionHeader('Medication Details'),
              const SizedBox(height: 16),

              // Medicine name card (read-only)
              _buildInfoCard(
                label: 'Medicine Name',
                value: widget.medicine.name,
                icon: Icons.medication,
              ),
              const SizedBox(height: 16),

              // Dosage input
              _buildInputField(
                controller: _dosageCtrl,
                label: 'Dosage',
                hint: 'e.g., 500mg, 2 tablets',
                icon: Icons.science_outlined,
              ),
              const SizedBox(height: 24),

              // Schedule Section
              _buildSectionHeader('Treatment Schedule'),
              const SizedBox(height: 16),

              // End Date
              _datePicker(),
              const SizedBox(height: 16),

              // Times
              _timeSection(),
              const SizedBox(height: 24),

              // Status Section
              // _buildSectionHeader('Prescription Status'),
              // const SizedBox(height: 16),

              // Active toggle
              // _buildActiveToggle(),
              const SizedBox(height: 40),

              // Update button
              _buildUpdateButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ================== UI COMPONENTS ==================

  Widget _buildSectionHeader(String title) {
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

  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _primaryNavy.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _primaryNavy, size: 24),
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
                  value,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 18,
                    color: _textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: TextFormField(
        controller: controller,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          color: _textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            color: _textSecondary,
          ),
          hintStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 14,
            color: _textSecondary.withOpacity(0.6),
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _primaryNavy.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: _primaryNavy, size: 20),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Required field' : null,
      ),
    );
  }

  Widget _datePicker() {
    return InkWell(
      onTap: _pickEndDate,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(minHeight: 72),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _borderGrey, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                color: _primaryNavy,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Treatment End Date',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      color: _textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(_endDate),
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 18,
                      color: _textPrimary,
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

  Widget _timeSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderGrey, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _primaryNavy.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  color: _primaryNavy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Daily Schedule',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),

          if (_times.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                'No times scheduled yet',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  color: _textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _times.map((t) => _buildTimeChip(t)).toList(),
              ),
            ),

          const SizedBox(height: 16),

          // Add time button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              icon: Icon(Icons.add, color: _primaryNavy, size: 20),
              label: Text(
                'Add Time Slot',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _primaryNavy,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _primaryNavy, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _pickTime,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip(String time) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _primaryNavy.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primaryNavy.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 16, color: _primaryNavy),
          const SizedBox(width: 8),
          Text(
            _formatTime(time),
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _primaryNavy,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              setState(() => _times.remove(time));
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              child: Icon(Icons.close, size: 16, color: _textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String time24) {
    final parts = time24.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:$minute $period';
  }

  Widget _buildActiveToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isActive ? _primaryNavy.withOpacity(0.3) : _borderGrey,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isActive
                  ? _primaryNavy.withOpacity(0.1)
                  : _textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isActive ? Icons.check_circle : Icons.pause_circle_outline,
              color: _isActive ? _primaryNavy : _textSecondary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prescription Status',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    color: _textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isActive ? 'Active' : 'Paused',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 18,
                    color: _isActive ? _primaryNavy : _textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.1,
            child: Switch(
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              activeColor: _primaryNavy,
              activeTrackColor: _primaryNavy.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _updatePrescription,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          'Update Prescription',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // ================== DATA LOGIC (UNCHANGED) ==================

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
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
      setState(() => _endDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: _primaryNavy,
                onPrimary: Colors.white,
                surface: Colors.white,
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      final time =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

      if (!_times.contains(time)) {
        setState(() => _times.add(time));
      }
    }
  }

  Future<void> _updatePrescription() async {
    if (!_formKey.currentState!.validate() || _times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _times.isEmpty
                ? 'Please add at least one time slot'
                : 'Please fill all required fields',
            style: TextStyle(fontFamily: 'Roboto', fontSize: 16),
          ),
          backgroundColor: _sunsetOrange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('medicines')
        .doc(widget.medicine.id)
        .update({
          'dosage': _dosageCtrl.text.trim(),
          'times': _times,
          'endDate': Timestamp.fromDate(_endDate),
          'isActive': _isActive,
        });

    if (mounted) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                'Prescription updated successfully',
                style: TextStyle(fontFamily: 'Roboto', fontSize: 16),
              ),
            ],
          ),
          backgroundColor: _primaryNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}
