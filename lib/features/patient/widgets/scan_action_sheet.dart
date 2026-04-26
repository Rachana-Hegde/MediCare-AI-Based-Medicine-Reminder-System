import 'package:flutter/material.dart';

class ScanActionSheet extends StatelessWidget {
  final String selectedText;
  final VoidCallback onGoogleSearch;
  final VoidCallback onAskAI;

  const ScanActionSheet({
    super.key,
    required this.selectedText,
    required this.onGoogleSearch,
    required this.onAskAI,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Selected Text", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            selectedText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          ListTile(
            leading: const Icon(Icons.search),
            title: const Text("Search on Google"),
            onTap: onGoogleSearch,
          ),
        ],
      ),
    );
  }
}
