import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sartaroshgo/data/ai_service.dart';
import 'package:sartaroshgo/data/api_exception.dart';

void main() {
  group('AiService', () {
    test('throws ApiException when API key is empty', () async {
      final service = AiService(client: MockClient((_) async => http.Response('', 200)));

      await expectLater(
        service.recommendStyle(
          apiKey: '   ',
          faceShape: 'Oval',
          hairType: 'To\'g\'ri',
        ),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
      );
    });

    test('parses valid Gemini response JSON into AiSuggestion', () async {
      final mock = MockClient((request) async {
        expect(request.url.host, 'generativelanguage.googleapis.com');
        expect(request.url.queryParameters['key'], 'test-key');
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'styleName': 'Textured Crop',
                        'description': 'Qalin sochlar uchun qulay va ozoda ko\'rinish beradi.',
                        'barberNote': 'Yonlari 2 mm mid fade, tepasi qaychi bilan',
                        'recommendedServices': ['Erkaklar sochi olish'],
                      }),
                    }
                  ],
                },
              }
            ],
          }),
          200,
        );
      });

      final service = AiService(client: mock);
      final result = await service.recommendStyle(
        apiKey: 'test-key',
        faceShape: 'Kvadrat',
        hairType: 'Qalin',
      );

      expect(result.styleName, 'Textured Crop');
      expect(result.barberNote, 'Yonlari 2 mm mid fade, tepasi qaychi bilan');
      expect(result.recommendedServices, ['Erkaklar sochi olish']);
    });

    test('throws ApiException when Gemini returns non-200 status', () async {
      final mock = MockClient((_) async => http.Response('Bad key', 403));
      final service = AiService(client: mock);

      await expectLater(
        service.recommendStyle(
          apiKey: 'bad-key',
          faceShape: 'Oval',
          hairType: 'Jingalak',
        ),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
      );
    });
  });
}
