import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AddMedicinePage extends StatefulWidget {
  const AddMedicinePage({super.key});

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final nameCtrl = TextEditingController();
  final dosageCtrl = TextEditingController();
  final timesCtrl = TextEditingController(); // comma-separated
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 7));

  bool loading = false;

  // Color Palette - Clinical Serenity meets Human Warmth
  static const deepTeal = Color(0xFF004D40);
  static const softSlateBlue = Color(0xFFF0F4F8);
  static const coral = Color(0xFFFF7F50);
  static const amber = Color(0xFFFFB300);
  static const white = Colors.white;
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B7280);

  @override
  void dispose() {
    nameCtrl.dispose();
    dosageCtrl.dispose();
    timesCtrl.dispose();
    super.dispose();
  }

  Future<void> saveMedicine() async {
    // Validation
    if (nameCtrl.text.trim().isEmpty) {
      _showSnackBar("Please enter medicine name", Icons.warning_rounded, coral);
      return;
    }

    if (dosageCtrl.text.trim().isEmpty) {
      _showSnackBar("Please enter dosage", Icons.warning_rounded, coral);
      return;
    }

    if (timesCtrl.text.trim().isEmpty) {
      _showSnackBar(
        "Please enter at least one time",
        Icons.warning_rounded,
        coral,
      );
      return;
    }

    // Validate time format
    final times = timesCtrl.text.split(',').map((e) => e.trim()).toList();
    for (final time in times) {
      if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(time)) {
        _showSnackBar(
          "Invalid time format. Use HH:mm (e.g., 08:00)",
          Icons.warning_rounded,
          coral,
        );
        return;
      }
    }

    if (endDate.isBefore(startDate)) {
      _showSnackBar(
        "End date must be after start date",
        Icons.warning_rounded,
        coral,
      );
      return;
    }

    setState(() => loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('medicines').add({
        "patientId": uid,
        "name": nameCtrl.text.trim(),
        "dosage": dosageCtrl.text.trim(),
        "times": times,
        "startDate": Timestamp.fromDate(startDate),
        "endDate": Timestamp.fromDate(endDate),
        "isActive": true,
      });

      setState(() => loading = false);

      if (mounted) {
        _showSnackBar(
          "Medicine added successfully!",
          Icons.check_circle_rounded,
          Colors.green.shade600,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => loading = false);

      if (mounted) {
        _showSnackBar(
          "Error: ${e.toString()}",
          Icons.error_rounded,
          Colors.red.shade600,
        );
      }
    }
  }

  void _showSnackBar(String message, IconData icon, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: deepTeal,
              onPrimary: white,
              surface: white,
              onSurface: textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => startDate = picked);
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: deepTeal,
              onPrimary: white,
              surface: white,
              onSurface: textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => endDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softSlateBlue,

      /* ---------- APP BAR ---------- */
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: deepTeal),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Add Medicine",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            Text(
              "Schedule your medication",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: textSecondary,
              ),
            ),
          ],
        ),
        toolbarHeight: 80,
      ),

      /* ---------- BODY ---------- */
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /* ---------- MEDICINE ICON ---------- */
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [amber, amber.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: amber.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.medication_liquid_rounded,
                  size: 50,
                  color: white,
                ),
              ),
            ),

            const SizedBox(height: 32),

            /* ---------- FORM CONTAINER ---------- */
            Container(
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /* ---------- MEDICINE NAME ---------- */
                  _buildLabel("Medicine Name", Icons.medication_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: nameCtrl,
                    hintText: "e.g., Aspirin, Paracetamol",
                    icon: Icons.medical_services_outlined,
                  ),

                  const SizedBox(height: 24),

                  /* ---------- DOSAGE ---------- */
                  _buildLabel("Dosage", Icons.science_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: dosageCtrl,
                    hintText: "e.g., 500mg, 2 tablets",
                    icon: Icons.balance_rounded,
                  ),

                  const SizedBox(height: 24),

                  /* ---------- TIMES ---------- */
                  _buildLabel("Times", Icons.access_time_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: timesCtrl,
                    hintText: "e.g., 08:00, 14:00, 20:00",
                    icon: Icons.alarm_rounded,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      "Enter times in HH:mm format, separated by commas",
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),

            const SizedBox(height: 32),

            /* ---------- SAVE BUTTON ---------- */
            loading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(deepTeal),
                      strokeWidth: 3,
                    ),
                  )
                : SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: coral,
                        foregroundColor: white,
                        elevation: 4,
                        shadowColor: coral.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: saveMedicine,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_circle_rounded, size: 24),
                          const SizedBox(width: 12),
                          const Text(
                            "Add Medicine",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

            const SizedBox(height: 16),

            /* ---------- CANCEL BUTTON ---------- */
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textSecondary,
                  side: BorderSide(
                    color: textSecondary.withOpacity(0.3),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Cancel",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* ---------- HELPER WIDGETS ---------- */
  Widget _buildLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: deepTeal),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textPrimary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: softSlateBlue.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: deepTeal.withOpacity(0.1), width: 1.5),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 16,
            color: textSecondary.withOpacity(0.6),
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(icon, color: deepTeal.withOpacity(0.7), size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMM dd, yyyy').format(date),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
