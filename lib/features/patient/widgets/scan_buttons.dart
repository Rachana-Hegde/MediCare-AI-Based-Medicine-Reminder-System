import 'package:flutter/material.dart';

class ScanButtons extends StatelessWidget {
  final bool isScanning;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const ScanButtons({
    super.key,
    required this.isScanning,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isScanning ? null : onCameraTap,
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text("Camera"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isScanning ? null : onGalleryTap,
            icon: const Icon(Icons.photo_library_rounded),
            label: const Text("Gallery"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
