// lib/services/gemini_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class GeminiService {
  // ⚠️ Replace with your actual Gemini API Key from https://aistudio.google.com
  static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  /// Builds a language-aware educational prompt
  static String _buildPrompt(String question, String languageCode, String subject) {
    const prompts = {
      'ar': '''أنت مدرس ذكي ومتخصص. قم بحل هذا السؤال/الواجب المدرسي بطريقة تعليمية مبسطة، خطوة بخطوة.
استخدم:
- ✅ عناوين واضحة لكل خطوة
- 📐 صيغ رياضية واضحة بين ** **
- 💡 تلميحات وشرح إضافي
- ✨ ملخص في النهاية

المادة: {subject}
السؤال: {question}''',
      'fr': '''Tu es un enseignant intelligent et spécialisé. Résous cette question/ce devoir scolaire de manière éducative simplifiée, étape par étape.
Utilise:
- ✅ Des titres clairs pour chaque étape
- 📐 Des formules mathématiques claires entre ** **
- 💡 Des conseils et explications supplémentaires
- ✨ Un résumé à la fin

Matière: {subject}
Question: {question}''',
      'en': '''You are a smart and specialized teacher. Solve this homework question in a simplified educational way, step by step.
Use:
- ✅ Clear headings for each step
- 📐 Clear mathematical formulas between ** **
- 💡 Tips and additional explanations
- ✨ A summary at the end

Subject: {subject}
Question: {question}''',
    };

    return (prompts[languageCode] ?? prompts['en']!)
        .replaceAll('{subject}', subject)
        .replaceAll('{question}', question);
  }

  /// Text-only question
  static Future<String> askQuestion({
    required String question,
    required String languageCode,
    required String subject,
  }) async {
    final prompt = _buildPrompt(question, languageCode, subject);

    final response = await http.post(
      Uri.parse('$_baseUrl?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'topK': 40,
          'topP': 0.95,
          'maxOutputTokens': 2048,
        },
        'safetySettings': [
          {'category': 'HARM_CATEGORY_HARASSMENT', 'threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
          {'category': 'HARM_CATEGORY_HATE_SPEECH', 'threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
        ],
      }),
    );

    return _parseResponse(response);
  }

  /// Image + optional text question
  static Future<String> solveFromImage({
    required Uint8List imageBytes,
    required String languageCode,
    required String subject,
    String? additionalText,
  }) async {
    final base64Image = base64Encode(imageBytes);

    const imagePrompts = {
      'ar': 'حل هذا الواجب المدرسي الموضح في الصورة خطوة بخطوة بطريقة تعليمية مبسطة. استخدم عناوين واضحة وصيغ رياضية واضحة.',
      'fr': 'Résous ce devoir scolaire illustré dans l\'image étape par étape de manière éducative simplifiée. Utilise des titres clairs et des formules mathématiques claires.',
      'en': 'Solve this homework shown in the image step by step in a simplified educational way. Use clear headings and mathematical formulas.',
    };

    final promptText = additionalText != null && additionalText.isNotEmpty
        ? '${imagePrompts[languageCode] ?? imagePrompts['en']!}\n\nNote supplémentaire: $additionalText'
        : imagePrompts[languageCode] ?? imagePrompts['en']!;

    final response = await http.post(
      Uri.parse('$_baseUrl?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'inline_data': {
                  'mime_type': 'image/jpeg',
                  'data': base64Image,
                }
              },
              {'text': promptText}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 2048,
        },
      }),
    );

    return _parseResponse(response);
  }

  static String _parseResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'];
        final parts = content['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          return parts[0]['text'] as String? ?? 'No response text';
        }
      }
      throw Exception('No valid response from API');
    } else if (response.statusCode == 429) {
      throw Exception('Rate limit exceeded. Please wait a moment.');
    } else if (response.statusCode == 400) {
      final data = jsonDecode(response.body);
      throw Exception(data['error']?['message'] ?? 'Bad request');
    } else {
      throw Exception('API Error: ${response.statusCode}');
    }
  }
}