import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ai_suggestion.dart';
import 'api_exception.dart';

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const envApiKey = String.fromEnvironment('GEMINI_API_KEY');

  Future<AiSuggestion> recommendStyle({
    required String apiKey,
    required String faceShape,
    required String hairType,
    String? extraNotes,
  }) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      throw ApiException(400, 'Gemini API kaliti kiritilmagan');
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/gemini-2.5-flash:generateContent',
      {'key': key},
    );

    final prompt = '''
You are a men's barber style assistant for Tashkent clients.
Client face shape: $faceShape
Client hair type: $hairType
Client request: ${extraNotes == null || extraNotes.trim().isEmpty ? 'clean everyday look' : extraNotes.trim()}

Reply in Uzbek (Latin script) as a JSON object with keys:
- "styleName": short haircut name
- "description": 2 short sentences explaining why it fits
- "barberNote": short instruction for the barber (e.g. "Yonlari 2 mm fade, tepasi teksturali")
- "recommendedServices": array of 1 to 2 service titles from: ["Erkaklar sochi olish", "Soqol tekislash", "Qirol soqol olish va issiq sochiq", "Soch yuvish va styling"]
''';

    try {
      final response = await _client
          .post(
            uri,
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
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw ApiException(
          response.statusCode,
          'AI xizmati javob bermadi (${response.statusCode})',
        );
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final candidates = body['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw ApiException(500, 'AI tavsiya qaytarmadi');
      }
      final content = candidates[0]['content'] as Map<String, dynamic>;
      final parts = content['parts'] as List;
      final text = parts[0]['text'] as String;
      final parsed = jsonDecode(text) as Map<String, dynamic>;
      return AiSuggestion.fromJson(parsed);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(0, 'AI javobi kechikdi, qayta urinib ko\'ring');
    } on http.ClientException {
      throw ApiException(0, 'AI xizmatiga ulanib bo\'lmadi');
    } on FormatException {
      throw ApiException(0, 'AI javobini o\'qib bo\'lmadi');
    }
  }
}
