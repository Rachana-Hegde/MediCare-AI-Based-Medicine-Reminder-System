import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';

class EditProfilePage extends StatefulWidget {
  final PatientModel patient;

  const EditProfilePage({super.key, required this.patient});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nameCtrl;
  late TextEditingController ageCtrl;
  String gender = '';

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
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.patient.name);
    ageCtrl = TextEditingController(
      text: widget.patient.age == 0 ? '' : widget.patient.age.toString(),
    );
    gender = widget.patient.gender;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    ageCtrl.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    // Validation
    if (nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Text(
                "Please enter your name",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (ageCtrl.text.trim().isEmpty || int.tryParse(ageCtrl.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Text(
                "Please enter a valid age",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (gender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Text(
                "Please select your gender",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('patients').doc(uid).update({
        "name": nameCtrl.text.trim(),
        "age": int.tryParse(ageCtrl.text) ?? 0,
        "gender": gender,
      });

      setState(() => loading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 12),
                const Text(
                  "Profile updated successfully!",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => loading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Error: ${e.toString()}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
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
              "Edit Profile",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            Text(
              "Update your personal information",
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
            /* ---------- PROFILE ICON ---------- */
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [deepTeal, deepTeal.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: deepTeal.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.person_rounded, size: 50, color: white),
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
                  /* ---------- NAME FIELD ---------- */
                  _buildLabel("Full Name", Icons.badge_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: nameCtrl,
                    hintText: "Enter your full name",
                    icon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.name,
                  ),

                  const SizedBox(height: 24),

                  /* ---------- AGE FIELD ---------- */
                  _buildLabel("Age", Icons.cake_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: ageCtrl,
                    hintText: "Enter your age",
                    icon: Icons.numbers_rounded,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  /* ---------- GENDER FIELD ---------- */
                  _buildLabel("Gender", Icons.wc_rounded),
                  const SizedBox(height: 8),
                  _buildGenderDropdown(),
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
                      onPressed: saveProfile,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded, size: 24),
                          const SizedBox(width: 12),
                          const Text(
                            "Save Changes",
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
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: softSlateBlue.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: deepTeal.withOpacity(0.1), width: 1.5),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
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

  Widget _buildGenderDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: softSlateBlue.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: deepTeal.withOpacity(0.1), width: 1.5),
      ),
      child: DropdownButtonFormField<String>(
        value: gender.isEmpty ? null : gender,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        decoration: InputDecoration(
          hintText: "Select your gender",
          hintStyle: TextStyle(
            fontSize: 16,
            color: textSecondary.withOpacity(0.6),
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            Icons.person_outline_rounded,
            color: deepTeal.withOpacity(0.7),
            size: 22,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        dropdownColor: white,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: deepTeal,
          size: 28,
        ),
        items: [
          DropdownMenuItem(
            value: "Male",
            child: Row(
              children: [
                Icon(Icons.male_rounded, color: deepTeal, size: 20),
                const SizedBox(width: 12),
                const Text("Male"),
              ],
            ),
          ),
          DropdownMenuItem(
            value: "Female",
            child: Row(
              children: [
                Icon(Icons.female_rounded, color: coral, size: 20),
                const SizedBox(width: 12),
                const Text("Female"),
              ],
            ),
          ),
          DropdownMenuItem(
            value: "Other",
            child: Row(
              children: [
                Icon(Icons.transgender_rounded, color: amber, size: 20),
                const SizedBox(width: 12),
                const Text("Other"),
              ],
            ),
          ),
        ],
        onChanged: (val) => setState(() => gender = val ?? ''),
      ),
    );
  }
}
