import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sartaroshgo/data/api_client.dart';
import 'package:sartaroshgo/data/api_exception.dart';

void main() {
  group('ApiClient', () {
    test('barbers sends query parameters and parses list', () async {
      late Uri capturedUri;
      final mock = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'name': 'Azizbek Tursunov',
              'salonName': 'Chorsu Classic',
              'district': 'Chorsu',
              'address': 'Zarqar 14',
              'rating': 4.9,
              'reviewsCount': 20,
              'imageUrl': null,
              'experienceYears': 7,
              'startingPrice': 80000,
              'availableServices': [1],
            }
          ]),
          200,
        );
      });

      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);
      final list = await api.barbers(district: 'Chorsu', q: 'Aziz', sort: 'price');

      expect(capturedUri.path, '/api/barbers');
      expect(capturedUri.queryParameters['district'], 'Chorsu');
      expect(capturedUri.queryParameters['q'], 'Aziz');
      expect(capturedUri.queryParameters['sort'], 'price');
      expect(list.length, 1);
      expect(list.first.name, 'Azizbek Tursunov');
    });

    test('slots sends date and serviceIds query parameter', () async {
      late Uri capturedUri;
      final mock = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'barberId': 3,
            'date': '2026-12-10',
            'slotMinutes': 30,
            'requiredMinutes': 60,
            'slots': [],
          }),
          200,
        );
      });

      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);
      await api.slots(3, DateTime(2026, 12, 10), [1, 2]);

      expect(capturedUri.path, '/api/barbers/3/slots');
      expect(capturedUri.queryParameters['date'], '2026-12-10');
      expect(capturedUri.queryParameters['serviceIds'], '1,2');
    });

    test('parses 400 validation errors and 409 conflict into ApiException', () async {
      final mock400 = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'status': 400,
            'detail': 'Validation failed',
            'errors': {'clientPhone': 'Telefon noto\'g\'ri'},
          }),
          400,
        );
      });

      final api400 = ApiClient(baseUrl: 'http://localhost:8080', client: mock400);
      await expectLater(
        api400.createBooking(
          barberId: 1,
          serviceIds: [1],
          date: DateTime(2026, 12, 10),
          slotTime: '14:00',
          clientName: 'Jasur',
          clientPhone: '123',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.status, 'status', 400)
              .having((e) => e.fieldErrors['clientPhone'], 'phone error', 'Telefon noto\'g\'ri'),
        ),
      );

      final mock409 = MockClient((_) async {
        return http.Response(
          jsonEncode({'status': 409, 'detail': 'Tanlangan vaqt band'}),
          409,
        );
      });
      final api409 = ApiClient(baseUrl: 'http://localhost:8080', client: mock409);
      await expectLater(
        api409.cancelBooking(9),
        throwsA(isA<ApiException>().having((e) => e.isConflict, 'isConflict', isTrue)),
      );
    });

    test('triggers onUnauthorized callback on 401 for protected routes', () async {
      var unauthorizedCalled = false;
      final mock = MockClient((_) async {
        return http.Response(jsonEncode({'detail': 'Unauthorized'}), 401);
      });

      final api = ApiClient(
        baseUrl: 'http://localhost:8080',
        client: mock,
        onUnauthorized: () => unauthorizedCalled = true,
      );

      await expectLater(api.me(), throwsA(isA<ApiException>()));
      expect(unauthorizedCalled, isTrue);
    });

    test('maps network ClientException to friendly ApiException', () async {
      final mock = MockClient((_) async {
        throw http.ClientException('Connection refused');
      });

      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);
      await expectLater(
        api.districts(),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 0)),
      );
    });
  });
}
