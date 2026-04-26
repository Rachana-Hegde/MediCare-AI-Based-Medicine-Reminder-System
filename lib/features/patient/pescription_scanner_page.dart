import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'widgets/scan_buttons.dart';
import 'widgets/scan_action_sheet.dart';
import 'widgets/scan_helpers.dart';

class PrescriptionScannerPage extends StatefulWidget {
  const PrescriptionScannerPage({super.key});

  @override
  State<PrescriptionScannerPage> createState() =>
      _PrescriptionScannerPageState();
}

class _PrescriptionScannerPageState extends State<PrescriptionScannerPage> {
  final ImagePicker _picker = ImagePicker();

  bool isScanning = false;
  String scannedText = "";
  String _selectedText = "";
  late TextEditingController _editableTextController;

  // Color Palette - Clinical Serenity meets Human Warmth
  static const deepTeal = Color(0xFF004D40);
  static const softSlateBlue = Color(0xFFF0F4F8);
  static const coral = Color(0xFFFF7F50);
  static const amber = Color(0xFFFFB300);
  static const white = Colors.white;
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B7280);

  // ================== OCR LOGIC ==================

  Future<void> _processImage(XFile image) async {
    setState(() {
      isScanning = true;
      scannedText = "";
    });

    final inputImage = InputImage.fromFile(File(image.path));
    final textRecognizer = TextRecognizer();

    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      setState(() {
        scannedText = recognizedText.text.isEmpty
            ? "No text detected."
            : recognizedText.text;
      });

      if (recognizedText.text.isNotEmpty) {
        _showSnackBar(
          "Prescription scanned successfully!",
          Icons.check_circle_rounded,
          Colors.green.shade600,
        );
      }
    } catch (e) {
      setState(() {
        scannedText = "Failed to scan image.\nPlease try again.";
      });

      _showSnackBar(
        "Failed to scan image. Please try again.",
        Icons.error_rounded,
        Colors.red.shade600,
      );
    } finally {
      await textRecognizer.close();
      setState(() {
        isScanning = false;
      });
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

  // ================== IMAGE PICKERS ==================

  Future<void> _scanFromCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      await _processImage(image);
    }
  }

  Future<void> _scanFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      await _processImage(image);
    }
  }

  // ================== TEXT SELECTION ==================

  void _onTextSelected(String text) {
    _selectedText = text.trim();
    if (_selectedText.isEmpty) return;

    _editableTextController = TextEditingController(text: _selectedText);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _buildActionSheet(),
    );
  }

  Widget _buildActionSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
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
                color: textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Selected text header
          Row(
            children: [
              Icon(Icons.text_fields_rounded, color: deepTeal, size: 24),
              const SizedBox(width: 12),
              const Text(
                "Selected Text",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Selected text display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: softSlateBlue.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: deepTeal.withOpacity(0.2), width: 1.5),
            ),
            child: TextField(
              controller: _editableTextController,
              maxLines: null,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Edit text before searching",
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Google Search Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: deepTeal,
                foregroundColor: white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await searchOnGoogle(_selectedText);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_rounded, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    "Search on Google",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Ask AI Button
          // SizedBox(
          //   width: double.infinity,
          //   height: 56,
          //   child: ElevatedButton(
          //     style: ElevatedButton.styleFrom(
          //       backgroundColor: amber,
          //       foregroundColor: white,
          //       elevation: 2,
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(20),
          //       ),
          //     ),
          //     onPressed: () {
          //       Navigator.pop(context);
          //       _askAI();
          //     },
          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.center,
          //       children: [
          //         const Icon(Icons.psychology_rounded, size: 24),
          //         const SizedBox(width: 12),
          //         const Text(
          //           "Ask AI",
          //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),

          // Cancel Button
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

          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  // ================== AI DIALOG ==================

  Future<void> _askAI() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.psychology_rounded,
                color: amber,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "AI Explanation",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ],
        ),
        content: FutureBuilder<String>(
          future: askGeminiAboutMedicine(_selectedText),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SizedBox(
                height: 100,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(deepTeal),
                        strokeWidth: 3,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Analyzing...",
                        style: TextStyle(fontSize: 14, color: textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Container(
              constraints: const BoxConstraints(maxHeight: 400),
              child: SingleChildScrollView(
                child: Text(
                  snapshot.data!,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: textPrimary,
                  ),
                ),
              ),
            );
          },
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: deepTeal,
                foregroundColor: white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Close",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================== UI ==================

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
              "Prescription Scanner",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            Text(
              "Scan and analyze prescriptions",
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /* ---------- SCANNER ICON ---------- */
            if (scannedText.isEmpty && !isScanning)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [coral, coral.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: coral.withOpacity(0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  size: 60,
                  color: white,
                ),
              ),

            if (scannedText.isEmpty && !isScanning) const SizedBox(height: 24),

            if (scannedText.isEmpty && !isScanning)
              Column(
                children: [
                  const Text(
                    "Ready to Scan",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Capture or upload a prescription to extract text",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: textSecondary),
                  ),
                ],
              ),

            const SizedBox(height: 32),

            /* ---------- CAMERA & GALLERY BUTTONS ---------- */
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
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Camera Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: deepTeal,
                        foregroundColor: white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        disabledBackgroundColor: textSecondary.withOpacity(0.3),
                      ),
                      onPressed: isScanning ? null : _scanFromCamera,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_rounded, size: 28),
                          const SizedBox(width: 12),
                          const Text(
                            "Scan from Camera",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Gallery Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: amber,
                        foregroundColor: white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        disabledBackgroundColor: textSecondary.withOpacity(0.3),
                      ),
                      onPressed: isScanning ? null : _scanFromGallery,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.photo_library_rounded, size: 28),
                          const SizedBox(width: 12),
                          const Text(
                            "Choose from Gallery",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            /* ---------- LOADING STATE ---------- */
            if (isScanning)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: deepTeal.withOpacity(0.2),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(deepTeal),
                          strokeWidth: 4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "Scanning Prescription...",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Please wait while we extract the text",
                        style: TextStyle(fontSize: 16, color: textSecondary),
                      ),
                    ],
                  ),
                ),
              ),

            /* ---------- OCR RESULT ---------- */
            if (scannedText.isNotEmpty && !isScanning)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.description_rounded,
                          color: deepTeal,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Extracted Text",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tap and hold to select text for more options",
                      style: TextStyle(
                        fontSize: 14,
                        color: textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: deepTeal.withOpacity(0.2),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            scannedText,
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.6,
                              color: textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            onSelectionChanged: (selection, cause) {
                              if (selection.baseOffset !=
                                  selection.extentOffset) {
                                final selected = scannedText.substring(
                                  selection.start,
                                  selection.end,
                                );
                                _onTextSelected(selected);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
