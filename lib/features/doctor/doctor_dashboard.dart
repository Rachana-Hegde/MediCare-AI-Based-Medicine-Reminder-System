import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'doctor_home_page.dart';
import 'patients_page.dart';
import 'prescriptions_page.dart';
import 'reports_page.dart';
import 'doctor_profile_page.dart';

class DoctorDashboardPage extends StatefulWidget {
  const DoctorDashboardPage({super.key});

  @override
  State<DoctorDashboardPage> createState() => _DoctorDashboardPageState();
}

class _DoctorDashboardPageState extends State<DoctorDashboardPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DoctorHomePage(),
    PatientsPage(),
    PrescriptionsPage(),
    ReportsPage(),
    DoctorProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    print(FirebaseAuth.instance.currentUser!.uid);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: const Color(0xFF1A237E).withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: const Color(0xFF1A237E),
              unselectedItemColor: const Color(0xFF455A64).withOpacity(0.5),
              selectedLabelStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
              items: [
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.home_outlined, 0),
                  activeIcon: _buildNavIcon(Icons.home, 0, isActive: true),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.people_outline, 1),
                  activeIcon: _buildNavIcon(Icons.people, 1, isActive: true),
                  label: 'Patients',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.medication_outlined, 2),
                  activeIcon: _buildNavIcon(
                    Icons.medication,
                    2,
                    isActive: true,
                  ),
                  label: 'Meds',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.bar_chart_outlined, 3),
                  activeIcon: _buildNavIcon(Icons.bar_chart, 3, isActive: true),
                  label: 'Reports',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.person_outline, 4),
                  activeIcon: _buildNavIcon(Icons.person, 4, isActive: true),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF1A237E).withOpacity(0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 24),
    );
  }
}
