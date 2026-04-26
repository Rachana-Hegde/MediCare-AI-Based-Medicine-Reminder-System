import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medicine_app/core/notifications/notification_service.dart';
import 'package:medicine_app/features/auth/pages/login_page.dart';
import 'package:medicine_app/features/auth/pages/role_selection_page.dart';
import 'package:medicine_app/features/patient/add_medicine_page.dart';
import 'package:medicine_app/features/patient/data/models/medicine_log_model.dart';
import 'package:medicine_app/features/patient/data/models/medicine_model.dart';
import 'package:medicine_app/features/patient/data/models/patient_model.dart';
import 'package:medicine_app/features/patient/edit_profile_page.dart';
import 'package:medicine_app/features/patient/pescription_scanner_page.dart';
import 'package:medicine_app/features/patient/services/medicine_log_service.dart';
import 'package:medicine_app/features/patient/services/medicine_service.dart';
import 'package:medicine_app/features/patient/services/patient_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> requestExactAlarmPermission() async {
  if (!Platform.isAndroid) return;

  final plugin = FlutterLocalNotificationsPlugin();
  final androidPlugin = plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  if (androidPlugin == null) return;

  final bool? granted = await androidPlugin.requestExactAlarmsPermission();

  if (granted == true) {
    debugPrint("✅ Exact alarm permission granted");
  } else {
    debugPrint("⚠️ Exact alarm permission NOT granted or not required");
  }
}

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

/* ---------- Upcoming Dose Helper ---------- */
class UpcomingDose {
  final MedicineModel medicine;
  final DateTime time;

  UpcomingDose(this.medicine, this.time);
}

class _PatientDashboardState extends State<PatientDashboard> {
  final PatientService _patientService = PatientService();
  final MedicineService _medicineService = MedicineService();

  PatientModel? patient;
  List<MedicineModel> medicines = [];
  UpcomingDose? nextDose;
  Timer? missTimer;
  final logService = MedicineLogService();
  List<MedicineLogModel> missedLogs = [];
  String nextDoseStatus = "pending"; // pending | taken | missed

  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    NotificationService().requestNotificationPermission();
    requestExactAlarmPermission();

    loadPatient();
  }

  /* ---------- LOAD DATA ---------- */
  Future<void> scheduleMedicineNotifications(
    List<MedicineModel> medicines,
  ) async {
    final notifier = NotificationService();

    // await notifier.cancelAll(); // ONCE

    int id = 0;
    final now = DateTime.now();

    for (final med in medicines) {
      for (final t in med.times) {
        final parts = t.split(':');
        final scheduled = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );

        if (scheduled.isAfter(now)) {
          await notifier.scheduleNotification(
            id: id++,
            title: "💊 Medicine Reminder",
            body: "${med.name} • ${med.dosage}",
            scheduledTime: scheduled,
          );
        }
      }
    }
  }

  Future<void> loadPatient() async {
    try {
      final patientData = await _patientService.getCurrentPatient();
      final todayMeds = await _medicineService.getTodayMedicines();
      final UpcomingDose? upcomingDose = getNextDose(todayMeds);
      final todayMissed = await logService.getTodayMissedLogs();

      await scheduleMedicineNotifications(todayMeds);

      // 🔥 CREATE LOG + START MISS TIMER
      if (upcomingDose != null) {
        await logService.createLog(
          medicine: upcomingDose.medicine,
          scheduledTime: upcomingDose.time,
        );

        final diff = upcomingDose.time.difference(DateTime.now());

        if (upcomingDose != null) {
          final log = await logService.getLog(
            medicine: upcomingDose.medicine,
            scheduledTime: upcomingDose.time,
          );

          nextDoseStatus = log?.status ?? "pending";
        }

        missTimer?.cancel();

        if (!diff.isNegative) {
          missTimer = Timer(diff + const Duration(minutes: 1), () {
            logService.markMissed(
              medicine: upcomingDose.medicine,
              scheduledTime: upcomingDose.time,
            );
          });
        }
      }

      setState(() {
        patient = patientData;
        medicines = todayMeds;
        nextDose = upcomingDose;

        missedLogs = todayMissed;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  /* ---------- NEXT DOSE LOGIC ---------- */
  UpcomingDose? getNextDose(List<MedicineModel> meds) {
    final now = DateTime.now();
    final List<UpcomingDose> upcoming = [];

    for (final med in meds) {
      for (final t in med.times) {
        final parts = t.split(':');
        final doseTime = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );

        final isMissed = missedLogs.any(
          (log) =>
              log.medicineId == med.id &&
              log.scheduledTime.isAtSameMomentAs(doseTime),
        );

        if (doseTime.isAfter(now) && !isMissed) {
          upcoming.add(UpcomingDose(med, doseTime));
        }
      }
    }

    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.time.compareTo(b.time));
    return upcoming.first;
  }

  @override
  Widget build(BuildContext context) {
    // Color Palette - Clinical Serenity meets Human Warmth
    const deepTeal = Color(0xFF004D40);
    const softSlateBlue = Color(0xFFF0F4F8);
    const coral = Color(0xFFFF7F50);
    const amber = Color(0xFFFFB300);
    const white = Colors.white;
    const textPrimary = Color(0xFF1A1A1A);
    const textSecondary = Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: softSlateBlue,

      /* ---------- APP BAR ---------- */
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        toolbarHeight: 80,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "MediCare+",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: deepTeal,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              "Your Health Companion",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Material(
              color: white,
              borderRadius: BorderRadius.circular(16),
              elevation: 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RoleSelectionPage(),
                    ),
                    (route) => false,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(Icons.logout_rounded, color: deepTeal, size: 24),
                ),
              ),
            ),
          ),
        ],
      ),

      /* ---------- FLOATING ACTION BUTTON ---------- */
      floatingActionButton: Container(
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [coral, Color(0xFFFF6B3D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: coral.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () async {
              final res = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddMedicinePage()),
              );
              if (res == true) loadPatient();
            },
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),

      /* ---------- BODY ---------- */
      body: loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(deepTeal),
                strokeWidth: 3,
              ),
            )
          : error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: coral),
                  const SizedBox(height: 16),
                  Text(
                    error!,
                    style: TextStyle(fontSize: 16, color: textPrimary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /* ---------- WELCOME HEADER ---------- */
                  Text(
                    "Hello, ${patient!.name.isEmpty ? 'there' : patient!.name.split(' ').first} 👋",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Here's your health overview for today",
                    style: TextStyle(
                      fontSize: 16,
                      color: textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 24),

                  /* ---------- PATIENT INFO CARD ---------- */
                  Container(
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(24),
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: deepTeal.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                color: deepTeal,
                                size: 28,
                              ),
                            ),

                            const SizedBox(width: 16),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Patient Profile",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Your personal information",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ✏️ Edit Button
                            IconButton(
                              onPressed: () async {
                                final updated = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EditProfilePage(patient: patient!),
                                  ),
                                );

                                if (updated == true) {
                                  loadPatient(); // 🔥 refetch data
                                }
                              },
                              icon: Icon(Icons.edit_rounded, color: deepTeal),
                              tooltip: "Edit Profile",
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        Divider(color: Colors.grey.shade200, height: 1),
                        const SizedBox(height: 20),
                        _buildInfoRow(
                          Icons.badge_rounded,
                          "Name",
                          patient!.name.isEmpty ? 'Not set' : patient!.name,
                          textPrimary,
                          textSecondary,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          Icons.cake_rounded,
                          "Age",
                          "${patient!.age} years",
                          textPrimary,
                          textSecondary,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          Icons.wc_rounded,
                          "Gender",
                          patient!.gender.isEmpty ? 'Not set' : patient!.gender,
                          textPrimary,
                          textSecondary,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  /* ---------- NEXT DOSE CARD ---------- */
                  if (nextDose != null)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [deepTeal, deepTeal.withOpacity(0.85)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: deepTeal.withOpacity(0.3),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.alarm_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Next Dose",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: white.withOpacity(0.9),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      nextDose!.medicine.name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  color: white.withOpacity(0.9),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Scheduled for ${TimeOfDay.fromDateTime(nextDose!.time).format(context)}",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: white.withOpacity(0.95),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          /* TAKE MEDICINE BUTTON */
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: nextDoseStatus == "taken"
                                    ? Colors.green.shade600
                                    : nextDoseStatus == "missed"
                                    ? Colors.grey
                                    : coral,
                                foregroundColor: white,
                                elevation: nextDoseStatus == "pending" ? 4 : 0,
                                shadowColor: coral.withOpacity(0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),

                              // 🔥 ENABLE ONLY IF PENDING
                              onPressed: nextDoseStatus == "pending"
                                  ? () async {
                                      missTimer?.cancel();

                                      await logService.markTaken(
                                        medicine: nextDose!.medicine,
                                        scheduledTime: nextDose!.time,
                                      );

                                      setState(() {
                                        nextDoseStatus = "taken";
                                      });

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: const [
                                              Icon(
                                                Icons.check_circle,
                                                color: Colors.white,
                                              ),
                                              SizedBox(width: 12),
                                              Text(
                                                "Dose marked as taken!",
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          backgroundColor:
                                              Colors.green.shade600,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          margin: const EdgeInsets.all(16),
                                        ),
                                      );
                                    }
                                  : null, // ❌ disables button

                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    nextDoseStatus == "taken"
                                        ? Icons.check_circle_rounded
                                        : nextDoseStatus == "missed"
                                        ? Icons.cancel_rounded
                                        : Icons.check_circle_rounded,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    nextDoseStatus == "pending"
                                        ? "Mark as Taken"
                                        : nextDoseStatus == "taken"
                                        ? "Marked as Taken"
                                        : "Dose Missed",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.green.shade200,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: Colors.green.shade700,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "All Done!",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "No more doses for today",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  /* ---------- MISSED DOSES ---------- */
                  if (missedLogs.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Icon(Icons.warning_rounded, color: coral, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          "Missed Doses Today",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...missedLogs.map((log) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: coral.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: coral.withOpacity(0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: coral.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: coral,
                              size: 26,
                            ),
                          ),
                          title: Text(
                            log.medicineName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "Scheduled: ${TimeOfDay.fromDateTime(log.scheduledTime).format(context)}",
                              style: TextStyle(
                                fontSize: 15,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],

                  const SizedBox(height: 28),

                  /* ---------- TODAY'S MEDICINES ---------- */
                  Row(
                    children: [
                      Icon(Icons.medication_rounded, color: deepTeal, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        "Today's Medicines",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  medicines.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.medical_services_outlined,
                                  size: 48,
                                  color: textSecondary.withOpacity(0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "No medicines scheduled for today",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: medicines.map((m) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: amber.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.medication_liquid_rounded,
                                    color: amber,
                                    size: 26,
                                  ),
                                ),
                                title: Text(
                                  m.name,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    "${m.dosage} • ${m.times.join(', ')}",
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: textSecondary,
                                    ),
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text("Delete Medicine"),
                                        content: Text(
                                          "Are you sure you want to delete this medicine?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await deleteMedicine(m.id);
                                      await loadPatient();
                                    }
                                  },
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 24),

                  // Scanner Section
                  Row(
                    children: [
                      Icon(
                        Icons.document_scanner_rounded,
                        color: deepTeal,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Scanner",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  GestureDetector(
                    onTap: () async {
                      // 👉 OPEN SCANNER HERE
                      await openPrescriptionScanner(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: deepTeal.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: deepTeal,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Scan Prescription",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Scan image to extract medicine details",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 18,
                            color: textSecondary.withOpacity(0.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> deleteMedicine(String medicineId) async {
    await FirebaseFirestore.instance
        .collection('medicines')
        .doc(medicineId)
        .delete();
  }

  Future<void> openPrescriptionScanner(BuildContext context) async {
    // 1️⃣ Pick image (camera)
    // 2️⃣ Run OCR
    // 3️⃣ Navigate to result screen OR show dialog

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrescriptionScannerPage()),
    );
  }

  /* ---------- HELPER WIDGET ---------- */
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
