import 'package:flutter/material.dart';
import 'package:medicine_app/features/patient/services/patient_service.dart';
import '../services/auth_service.dart';
import '../../patient/patient_dashboard.dart';
import '../../caregiver/caregiver_dashboard.dart';
import '../../doctor/doctor_dashboard.dart';

class LoginPage extends StatefulWidget {
  final String role;
  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  bool _obscurePassword = true;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  // Role-specific colors and icons
  Color get _accentColor {
    switch (widget.role) {
      case "patient":
        return const Color(0xFFFF7F50); // Coral
      case "caregiver":
        return const Color(0xFFFFB300); // Amber
      case "doctor":
        return const Color(0xFF00695C); // Teal
      default:
        return const Color(0xFFFF7F50);
    }
  }

  IconData get _roleIcon {
    switch (widget.role) {
      case "patient":
        return Icons.personal_injury_outlined;
      case "caregiver":
        return Icons.favorite_outline_rounded;
      case "doctor":
        return Icons.medical_services_outlined;
      default:
        return Icons.person_outline;
    }
  }

  String get _roleDisplayName {
    return widget.role[0].toUpperCase() + widget.role.substring(1);
  }

  void login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      // 1️⃣ Login and get uid
      final uid = await AuthService.login(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
        role: widget.role,
      );

      // 2️⃣ If patient → ensure patient doc exists
      if (widget.role == "patient") {
        final patientService = PatientService();
        await patientService.ensurePatientExists(uid);
      }

      if (!mounted) return;
      setState(() => loading = false);

      // 3️⃣ Navigate based on role
      Widget destination;

      switch (widget.role) {
        case "patient":
          destination = const PatientDashboard();
          break;
        case "caregiver":
          destination = const CaregiverDashboardPage();
          break;
        case "doctor":
          destination = const DoctorDashboardPage();
          break;
        default:
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(_buildSnackBar("Unknown role", isError: true));
          return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(_buildSnackBar(e.toString(), isError: true));
    }
  }

  SnackBar _buildSnackBar(String message, {bool isError = false}) {
    return SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      backgroundColor: isError ? Colors.red[700] : const Color(0xFF00695C),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF0F4F8), // Soft Slate Blue
              Color(0xFFFFFFFF),
              Color(0xFFF0F4F8),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // Back Button
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_rounded),
                          color: const Color(0xFF004D40),
                          iconSize: 24,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),

                        const SizedBox(height: 32),

                        // Header Section
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _accentColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _roleIcon,
                                size: 32,
                                color: _accentColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _roleDisplayName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: _accentColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const Text(
                                  "Login",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF004D40), // Deep Teal
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "Welcome back! Please sign in to continue",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey[600],
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Email Field
                        _buildInputField(
                          controller: emailCtrl,
                          label: "Email Address",
                          hint: "Enter your email",
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Password Field
                        _buildInputField(
                          controller: passwordCtrl,
                          label: "Password",
                          hint: "Enter your password",
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.grey[600],
                              size: 22,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 40),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: loading
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: _accentColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              _accentColor,
                                            ),
                                      ),
                                    ),
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _accentColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shadowColor: _accentColor.withOpacity(0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    "Sign In",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                        ),

                        const SizedBox(height: 24),

                        // Divider
                        // Row(
                        //   children: [
                        //     Expanded(child: Divider(color: Colors.grey[300])),
                        //     Padding(
                        //       padding: const EdgeInsets.symmetric(
                        //         horizontal: 16,
                        //       ),
                        //       child: Text(
                        //         "or",
                        //         style: TextStyle(
                        //           fontSize: 14,
                        //           color: Colors.grey[600],
                        //           fontWeight: FontWeight.w500,
                        //         ),
                        //       ),
                        //     ),
                        //     Expanded(child: Divider(color: Colors.grey[300])),
                        //   ],
                        // ),
                        const SizedBox(height: 24),

                        // Register Button
                        // Center(
                        //   child: TextButton(
                        //     onPressed: () {
                        //       Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //           builder: (_) =>
                        //               RegisterPage(role: widget.role),
                        //         ),
                        //       );
                        //     },
                        //     style: TextButton.styleFrom(
                        //       padding: const EdgeInsets.symmetric(
                        //         horizontal: 24,
                        //         vertical: 12,
                        //       ),
                        //     ),
                        //     // child: RichText(
                        //     //   text: TextSpan(
                        //     //     text: "Don't have an account? ",
                        //     //     style: TextStyle(
                        //     //       fontSize: 16,
                        //     //       color: Colors.grey[700],
                        //     //       fontWeight: FontWeight.w400,
                        //     //     ),
                        //     //     children: [
                        //     //       TextSpan(
                        //     //         text: "Register",
                        //     //         style: TextStyle(
                        //     //           fontSize: 16,
                        //     //           color: _accentColor,
                        //     //           fontWeight: FontWeight.w600,
                        //     //         ),
                        //     //       ),
                        //     //     ],
                        //     //   ),
                        //     // ),
                        //   ),
                        // ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF004D40), // Deep Teal
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            validator: validator,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF004D40),
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.grey[400],
              ),
              prefixIcon: Icon(
                icon,
                color: _accentColor.withOpacity(0.7),
                size: 22,
              ),
              suffixIcon: suffixIcon,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: _accentColor.withOpacity(0.5),
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
