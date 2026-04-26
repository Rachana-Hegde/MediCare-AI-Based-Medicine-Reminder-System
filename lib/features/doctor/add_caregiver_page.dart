import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/doctor/services/doctor_caregiver_service.dart';

class AddCaregiverPage extends StatefulWidget {
  const AddCaregiverPage({super.key});

  @override
  State<AddCaregiverPage> createState() => _AddCaregiverPageState();
}

class _AddCaregiverPageState extends State<AddCaregiverPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  String get _doctorId => FirebaseAuth.instance.currentUser!.uid;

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
          'Add Caregiver',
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
              // Avatar Section
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A237E).withOpacity(0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1A237E).withOpacity(0.1),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_add_outlined,
                    size: 48,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Caregiver Information',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create a new caregiver account to assist with patient care',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Inter',
                  color: const Color(0xFF455A64).withOpacity(0.8),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              // Personal Details Section
              const Text(
                'Personal Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              _field(_nameCtrl, 'Caregiver Name', icon: Icons.person_outline),
              _field(_emailCtrl, 'Email', icon: Icons.email_outlined),
              _field(
                _phoneCtrl,
                'Phone Number',
                icon: Icons.phone_outlined,
                hint: 'e.g. +91 98765 43210',
              ),

              const SizedBox(height: 28),

              // Account Security Section
              const Text(
                'Account Security',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              _field(
                _passwordCtrl,
                'Password',
                obscure: _obscurePassword,
                icon: Icons.lock_outline,
                hint: 'Share this with caregiver',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF455A64).withOpacity(0.6),
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  padding: const EdgeInsets.all(12),
                ),
              ),

              const SizedBox(height: 40),

              // Create Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _createCaregiver,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(
                      0xFF1A237E,
                    ).withOpacity(0.4),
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
                  child: _loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Create Caregiver'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ================= LOGIC =================

  Future<void> _createCaregiver() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final result = await DoctorCaregiverService.createCaregiver(
      doctorId: _doctorId,
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
    );

    setState(() => _loading = false);

    if (result == 'success') {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Caregiver created successfully',
            style: TextStyle(fontFamily: 'Inter'),
          ),
          backgroundColor: const Color(0xFF1A237E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result, style: const TextStyle(fontFamily: 'Inter')),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  // ================= UI HELPERS =================

  Widget _field(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    String? hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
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
          obscureText: obscure,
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
            suffixIcon: suffixIcon,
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
          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
        ),
      ),
    );
  }
}
