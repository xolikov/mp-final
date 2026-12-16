import 'package:flutter_test/flutter_test.dart';
import 'package:sartaroshgo/data/prefs_store.dart';
import 'package:sartaroshgo/models/ai_suggestion.dart';
import 'package:sartaroshgo/models/auth_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrefsStore', () {
    test('persists and clears token, user, district, baseUrl, and AI suggestion', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = PrefsStore(prefs);

      const user = AppUser(
        id: 7,
        fullName: 'Jasur Karimov',
        phone: '+998901234567',
        role: 'CLIENT',
      );
      const suggestion = AiSuggestion(
        styleName: 'Buzz Fade',
        description: 'Issiq kunlar uchun qulay.',
        barberNote: 'Tepasi 9 mm, yonlari fade',
        recommendedServices: ['Erkaklar sochi olish'],
      );

      await store.setToken('jwt-token');
      await store.setSavedUser(user);
      await store.setBaseUrl('http://192.168.1.5:8080');
      await store.setGeminiApiKey('gem-123');
      await store.setLastDistrict('Yunusobod');
      await store.setSavedAiSuggestion(suggestion);

      final reloaded = PrefsStore(await SharedPreferences.getInstance());
      expect(reloaded.token, 'jwt-token');
      expect(reloaded.savedUser?.fullName, 'Jasur Karimov');
      expect(reloaded.baseUrl, 'http://192.168.1.5:8080');
      expect(reloaded.geminiApiKey, 'gem-123');
      expect(reloaded.lastDistrict, 'Yunusobod');
      expect(reloaded.savedAiSuggestion?.styleName, 'Buzz Fade');

      await reloaded.clearAuth();
      expect(reloaded.token, isNull);
      expect(reloaded.savedUser, isNull);
      expect(reloaded.lastDistrict, 'Yunusobod');
    });
  });
}
