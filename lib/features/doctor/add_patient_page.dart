import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/features/doctor/doctor_dashboard.dart';
import 'package:medicine_app/features/doctor/doctor_home_page.dart';
import 'package:medicine_app/features/doctor/services/doctor_patient_service.dart';

class AddPatientPage extends StatefulWidget {
  const AddPatientPage({super.key});

  @override
  State<AddPatientPage> createState() => _AddPatientPageState();
}

class _AddPatientPageState extends State<AddPatientPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(); // 🔥 NEW
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String _gender = 'Male';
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
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => DoctorDashboardPage()),
              (route) => false, // This clears the entire navigation stack
            );
          },
          padding: const EdgeInsets.all(12), // 48dp touch target
        ),
        title: const Text(
          'Add Patient',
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
              const Text(
                'Patient Information',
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
                'Enter the details to create a new patient account',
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

              _field(_nameCtrl, 'Patient Name', icon: Icons.person_outline),
              _field(
                _ageCtrl,
                'Age',
                isNumber: true,
                icon: Icons.cake_outlined,
              ),
              _field(
                _phoneCtrl,
                'Phone Number', // 🔥 NEW
                isNumber: true,
                icon: Icons.phone_outlined,
                hint: 'e.g. +91 98765 43210',
              ),
              _genderPicker(),

              const SizedBox(height: 28),

              // Account Details Section
              const Text(
                'Account Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                  color: Color(0xFF1A237E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              _field(_emailCtrl, 'Email', icon: Icons.email_outlined),
              _field(
                _passwordCtrl,
                'Password',
                obscure: _obscurePassword,
                icon: Icons.lock_outline,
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
                  onPressed: _loading ? null : _createPatient,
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
                      : const Text('Create Patient'),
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

  Future<void> _createPatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final result = await DoctorPatientService.createPatient(
      doctorId: _doctorId,
      name: _nameCtrl.text.trim(),
      age: int.parse(_ageCtrl.text.trim()),
      gender: _gender,
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(), // 🔥 PASS PHONE
    );

    setState(() => _loading = false);

    if (result == 'success') {
      // Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Patient created successfully',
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
    TextEditingController ctrl,
    String label, {
    bool isNumber = false,
    bool obscure = false,
    required IconData icon,
    Widget? suffixIcon,
    String? hint,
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
          controller: ctrl,
          obscureText: obscure,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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

  Widget _genderPicker() {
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
        child: DropdownButtonFormField<String>(
          value: _gender,
          icon: Icon(
            Icons.arrow_drop_down,
            color: const Color(0xFF455A64).withOpacity(0.6),
          ),
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'Inter',
            color: Color(0xFF1A237E),
          ),
          decoration: InputDecoration(
            labelText: 'Gender',
            prefixIcon: Icon(
              Icons.wc_outlined,
              color: const Color(0xFF1A237E).withOpacity(0.6),
              size: 22,
            ),
            labelStyle: TextStyle(
              fontSize: 16,
              fontFamily: 'Inter',
              color: const Color(0xFF455A64).withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          dropdownColor: Colors.white,
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          onChanged: (v) => setState(() => _gender = v!),
        ),
      ),
    );
  }
}
