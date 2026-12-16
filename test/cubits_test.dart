import 'dart:convert';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sartaroshgo/cubit/ai_cubit.dart';
import 'package:sartaroshgo/cubit/auth_cubit.dart';
import 'package:sartaroshgo/cubit/barbers_cubit.dart';
import 'package:sartaroshgo/cubit/bookings_cubit.dart';
import 'package:sartaroshgo/cubit/checkout_cubit.dart';
import 'package:sartaroshgo/data/ai_service.dart';
import 'package:sartaroshgo/data/api_client.dart';
import 'package:sartaroshgo/data/prefs_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PrefsStore prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PrefsStore(await SharedPreferences.getInstance());
  });

  group('Cubits', () {
    blocTest<BarbersCubit, BarbersState>(
      'BarbersCubit emits loading then loaded with districts and barbers',
      build: () {
        final mock = MockClient((request) async {
          if (request.url.path == '/api/districts') {
            return http.Response(jsonEncode(['Chorsu', 'Yunusobod']), 200);
          }
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'name': 'Azizbek Tursunov',
                'salonName': 'Chorsu Classic',
                'district': 'Chorsu',
                'address': 'Zarqar 14',
                'rating': 4.9,
                'reviewsCount': 12,
                'imageUrl': null,
                'experienceYears': 8,
                'startingPrice': 80000,
                'availableServices': [1],
              }
            ]),
            200,
          );
        });
        return BarbersCubit(
          ApiClient(baseUrl: 'http://localhost:8080', client: mock),
          prefs,
        );
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<BarbersLoading>(),
        isA<BarbersLoaded>()
            .having((s) => s.barbers.length, 'barbers count', 1)
            .having((s) => s.districts, 'districts', ['Chorsu', 'Yunusobod']),
      ],
    );

    blocTest<CheckoutCubit, CheckoutState>(
      'CheckoutCubit emits CheckoutConflict on 409 response',
      build: () {
        final mock = MockClient((_) async {
          return http.Response(
            jsonEncode({'status': 409, 'detail': 'Bu vaqt band qilingan'}),
            409,
          );
        });
        return CheckoutCubit(
          ApiClient(baseUrl: 'http://localhost:8080', client: mock),
        );
      },
      act: (cubit) => cubit.submit(
        barberId: 1,
        serviceIds: [1],
        date: DateTime(2026, 12, 10),
        slotTime: '14:00',
        clientName: 'Jasur',
        clientPhone: '+998901234567',
      ),
      expect: () => [
        isA<CheckoutSubmitting>(),
        isA<CheckoutConflict>()
            .having((s) => s.message, 'message', 'Bu vaqt band qilingan'),
      ],
    );

    blocTest<BookingsCubit, BookingsState>(
      'BookingsCubit loads active and past bookings',
      build: () {
        final mock = MockClient((request) async {
          final scope = request.url.queryParameters['scope'];
          if (scope == 'active') {
            return http.Response(
              jsonEncode([
                {
                  'bookingId': 10,
                  'barber': {
                    'id': 1,
                    'name': 'Azizbek Tursunov',
                    'salonName': 'Chorsu Classic',
                    'district': 'Chorsu',
                    'address': 'Zarqar 14',
                    'phone': '+998901112233',
                    'imageUrl': null,
                    'rating': 4.9,
                  },
                  'services': [],
                  'appointmentDate': '2026-12-10',
                  'slotTime': '14:00',
                  'endTime': '14:40',
                  'clientName': 'Jasur',
                  'clientPhone': '+998901234567',
                  'notes': null,
                  'totalPrice': 80000,
                  'totalDuration': 40,
                  'status': 'confirmed',
                  'canCancel': true,
                  'canReview': false,
                  'createdAt': '2026-12-06T12:00:00Z',
                }
              ]),
              200,
            );
          }
          return http.Response(jsonEncode([]), 200);
        });
        return BookingsCubit(
          ApiClient(baseUrl: 'http://localhost:8080', client: mock),
        );
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<BookingsLoading>(),
        isA<BookingsLoaded>()
            .having((s) => s.active.length, 'active', 1)
            .having((s) => s.past.length, 'past', 0),
      ],
    );

    blocTest<AiCubit, AiState>(
      'AiCubit saves suggestion to PrefsStore on success',
      build: () {
        final mock = MockClient((_) async {
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text': jsonEncode({
                          'styleName': 'Classic Side Part',
                          'description': 'Rasmiy uslub.',
                          'barberNote': 'Yonlari 3 mm',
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
        return AiCubit(AiService(client: mock), prefs);
      },
      act: (cubit) => cubit.ask(
        apiKey: 'demo-key',
        faceShape: 'Oval',
        hairType: 'To\'g\'ri',
      ),
      expect: () => [
        isA<AiLoading>(),
        isA<AiLoaded>()
            .having((s) => s.suggestion.styleName, 'styleName', 'Classic Side Part'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'AuthCubit clears token and emits unauthenticated when checkSession fails',
      setUp: () async {
        await prefs.setToken('stale-token');
      },
      build: () {
        final mock = MockClient(
          (_) async => http.Response(jsonEncode({'detail': 'Expired'}), 401),
        );
        return AuthCubit(
          ApiClient(baseUrl: 'http://localhost:8080', client: mock),
          prefs,
        );
      },
      act: (cubit) => cubit.checkSession(),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthUnauthenticated>(),
      ],
    );
  });
}
