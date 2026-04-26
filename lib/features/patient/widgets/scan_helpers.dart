import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

Future<void> searchOnGoogle(String text) async {
  final query = Uri.encodeComponent(text);
  final url = Uri.parse("https://www.google.com/search?q=$query");

  await launchUrl(url, mode: LaunchMode.externalApplication);
}

const String _geminiApiKey = "AIzaSyA82hu6SgVgsQJeJjtnZC2YiKouPMS94yY";

final Map<String, String> _aiCache = {};

Future<String> askGeminiAboutMedicine(String selectedText) async {
  final cleanedText = selectedText.trim().toLowerCase();

  // Cache check
  if (_aiCache.containsKey(cleanedText)) {
    return _aiCache[cleanedText]!;
  }

  // ✅ CORRECT MODEL + ENDPOINT
  final url = Uri.parse(
    "https://generativelanguage.googleapis.com/v1beta/models/"
    "gemini-1.0-pro:generateContent?key=$_geminiApiKey",
  );

  final prompt =
      """
Explain this medicine for a patient in simple words:

$cleanedText

Include:
- What it is
- How to use
- Safety notes
""";

  try {
    final response = await http
        .post(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {"text": prompt},
                ],
              },
            ],
          }),
        )
        .timeout(const Duration(seconds: 6));

    if (response.statusCode != 200) {
      return "AI service is unavailable right now.";
    }

    final data = jsonDecode(response.body);

    if (data["candidates"] == null || data["candidates"].isEmpty) {
      return "No explanation available for this medicine.";
    }

    final result = data["candidates"][0]["content"]["parts"][0]["text"];

    _aiCache[cleanedText] = result;
    return result;
  } on TimeoutException {
    return "AI is taking too long. Please try again.";
  } catch (e) {
    return "Could not fetch explanation. Please try again later.";
  }
}
