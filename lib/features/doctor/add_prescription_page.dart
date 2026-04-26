import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:medicine_app/features/doctor/services/doctor_firestore_service.dart';

class AddPrescriptionPage extends StatefulWidget {
  final String patientId;
  const AddPrescriptionPage({super.key, required this.patientId});

  @override
  State<AddPrescriptionPage> createState() => _AddPrescriptionPageState();
}

class _AddPrescriptionPageState extends State<AddPrescriptionPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _medicineNameCtrl = TextEditingController();
  final TextEditingController _dosageCtrl = TextEditingController();

  final List<String> _times = [];

  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          iconSize: 24,
          onPressed: () => Navigator.pop(context),
          padding: const EdgeInsets.all(12), // 48dp touch target
        ),
        title: const Text(
          'Add Prescription',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
            letterSpacing: -0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFF1A237E).withOpacity(0.1),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Template Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.library_books_outlined, size: 22),
                  label: const Text('Use Saved Template'),
                  onPressed: _showTemplatePicker,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1A237E),
                    side: const BorderSide(color: Color(0xFF1A237E), width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Medicine Details Section
              const Text(
                'Medicine Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              _textField(
                controller: _medicineNameCtrl,
                label: 'Medicine Name',
                icon: Icons.medication_outlined,
              ),
              const SizedBox(height: 16),

              _textField(
                controller: _dosageCtrl,
                label: 'Dosage',
                hint: 'e.g. 1 tablet, 5ml',
                icon: Icons.local_pharmacy_outlined,
              ),
              const SizedBox(height: 28),

              // Schedule Section
              const Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              _datePicker(
                label: 'Start Date',
                value: _startDate,
                onTap: () => _pickDate(isStart: true),
              ),
              const SizedBox(height: 12),

              _datePicker(
                label: 'End Date',
                value: _endDate,
                onTap: () => _pickDate(isStart: false),
              ),
              const SizedBox(height: 28),

              _timeSection(),
              const SizedBox(height: 40),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() &&
                        _startDate != null &&
                        _endDate != null &&
                        _times.isNotEmpty) {
                      final service = DoctorFirestoreService();

                      await service.addPrescription(
                        patientId: widget.patientId,
                        name: _medicineNameCtrl.text.trim(),
                        dosage: _dosageCtrl.text.trim(),
                        times: _times,
                        startDate: _startDate!,
                        endDate: _endDate!,
                      );

                      Navigator.pop(context); // go back to patient details
                    } else {
                      // Show error feedback
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Please fill all required fields',
                            style: TextStyle(fontFamily: 'Inter'),
                          ),
                          backgroundColor: const Color(0xFFE57373),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                      letterSpacing: 0.2,
                    ),
                  ),
                  child: const Text('Save Prescription'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Widgets ----------
  void _showTemplatePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const _TemplatePickerSheet();
      },
    ).then((selectedTemplate) {
      if (selectedTemplate != null) {
        setState(() {
          _medicineNameCtrl.text = selectedTemplate['name'];
          _dosageCtrl.text = selectedTemplate['dosage'];
          _times
            ..clear()
            ..addAll(List<String>.from(selectedTemplate['times']));
        });
      }
    });
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF1A237E).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(
          fontSize: 16,
          fontFamily: 'Inter',
          color: Color(0xFF1A237E),
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF1A237E).withOpacity(0.6),
            size: 22,
          ),
          labelStyle: TextStyle(
            fontSize: 16,
            fontFamily: 'Inter',
            color: const Color(0xFF455A64).withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(
            fontSize: 15,
            fontFamily: 'Inter',
            color: const Color(0xFF455A64).withOpacity(0.4),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF1A237E).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: const Color(0xFF1A237E).withOpacity(0.6),
                  size: 22,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Inter',
                          color: const Color(0xFF455A64).withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value == null
                            ? 'Select date'
                            : value.toLocal().toString().split(' ')[0],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                          color: value == null
                              ? const Color(0xFF455A64).withOpacity(0.4)
                              : const Color(0xFF1A237E),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: const Color(0xFF455A64).withOpacity(0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _timeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Schedule Times',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
            color: Color(0xFF1A237E),
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),

        if (_times.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF1A237E).withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _times
                  .map(
                    (t) => Chip(
                      label: Text(t),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() => _times.remove(t));
                      },
                      backgroundColor: const Color(
                        0xFF1A237E,
                      ).withOpacity(0.08),
                      labelStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                        color: Color(0xFF1A237E),
                      ),
                      deleteIconColor: const Color(0xFF1A237E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide.none,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

        const SizedBox(height: 12),

        SizedBox(
          height: 48,
          child: TextButton.icon(
            icon: const Icon(Icons.add_circle_outline, size: 22),
            label: const Text('Add Time'),
            onPressed: _pickTime,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1A237E),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Pickers ----------

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1A237E),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1A237E),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true, // 🔥 force 24h picker UI
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF1A237E),
                onPrimary: Colors.white,
                onSurface: Color(0xFF1A237E),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');

      final time24 = '$hour:$minute';

      setState(() {
        _times.add(time24); // ✅ "08:00", "14:30"
      });
    }
  }
}

class _TemplatePickerSheet extends StatelessWidget {
  const _TemplatePickerSheet();

  String get _doctorId => FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF455A64).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Select Medicine Template',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),

              StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('medicine_templates')
                    .where('doctorId', isEqualTo: _doctorId)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          color: Color(0xFF1A237E),
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.library_books_outlined,
                              size: 64,
                              color: const Color(0xFF455A64).withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No saved templates',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Inter',
                                color: const Color(0xFF455A64).withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return LimitedBox(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                    child: ListView(
                      shrinkWrap: true,
                      children: snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final times = (data['times'] as List).join(', ');

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF1A237E).withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                Navigator.pop(context, data);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['name'],
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Inter',
                                        color: Color(0xFF1A237E),
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Dosage: ${data['dosage']}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontFamily: 'Inter',
                                        color: const Color(
                                          0xFF455A64,
                                        ).withOpacity(0.7),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Times: $times',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Inter',
                                        color: const Color(
                                          0xFF455A64,
                                        ).withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
