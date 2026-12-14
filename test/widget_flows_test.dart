import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sartaroshgo/cubit/auth_cubit.dart';
import 'package:sartaroshgo/cubit/barbers_cubit.dart';
import 'package:sartaroshgo/cubit/bookings_cubit.dart';
import 'package:sartaroshgo/data/api_client.dart';
import 'package:sartaroshgo/data/prefs_store.dart';
import 'package:sartaroshgo/models/auth_models.dart';
import 'package:sartaroshgo/models/barber.dart';
import 'package:sartaroshgo/models/booking.dart';
import 'package:sartaroshgo/screens/checkout_screen.dart';
import 'package:sartaroshgo/screens/directory_screen.dart';
import 'package:sartaroshgo/screens/my_bookings_screen.dart';
import 'package:sartaroshgo/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Widget flows', () {
    testWidgets('DirectoryScreen renders district chips and barber cards', (tester) async {
      final prefs = PrefsStore(await SharedPreferences.getInstance());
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
              'reviewsCount': 124,
              'imageUrl': null,
              'experienceYears': 8,
              'startingPrice': 80000,
              'availableServices': [1],
            }
          ]),
          200,
        );
      });
      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: api),
            RepositoryProvider.value(value: prefs),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => AuthCubit(api, prefs)),
              BlocProvider(create: (_) => BarbersCubit(api, prefs)),
            ],
            child: MaterialApp(
              theme: AppTheme.build(),
              home: const DirectoryScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Azizbek Tursunov'), findsOneWidget);
      expect(find.text('Chorsu'), findsWidgets);
      expect(find.text('Hammasi'), findsOneWidget);
      expect(find.text('1 ta usta'), findsOneWidget);
    });

    testWidgets('CheckoutScreen validates name and phone fields', (tester) async {
      SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
      final prefs = PrefsStore(await SharedPreferences.getInstance());
      final mock = MockClient((request) async {
        if (request.url.path == '/api/users/me') {
          return http.Response(
            jsonEncode({
              'id': 1,
              'fullName': 'Jasur Karimov',
              'phone': '+998901234567',
              'role': 'CLIENT',
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      });
      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);
      final authCubit = AuthCubit(api, prefs);
      authCubit.emit(
        const AuthAuthenticated(
          AppUser(id: 1, fullName: '', phone: '', role: 'CLIENT'),
        ),
      );

      const barber = BarberDetail(
        id: 1,
        name: 'Azizbek Tursunov',
        salonName: 'Chorsu Classic',
        district: 'Chorsu',
        address: 'Zarqar 14',
        phone: '+998901112233',
        bio: 'Tajribali usta',
        rating: 4.9,
        reviewsCount: 10,
        imageUrl: null,
        experienceYears: 8,
        workStart: '09:00',
        workEnd: '20:00',
        startingPrice: 80000,
        services: [
          ServiceItem(
            id: 1,
            title: 'Erkaklar sochi olish',
            priceUzs: 80000,
            durationMinutes: 40,
          ),
        ],
      );
      final draft = BookingDraft(
        barber: barber,
        services: barber.services,
        date: DateTime(2026, 12, 10),
        slotTime: '14:00',
      );

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: api),
            RepositoryProvider.value(value: prefs),
          ],
          child: BlocProvider.value(
            value: authCubit,
            child: MaterialApp(
              theme: AppTheme.build(),
              home: CheckoutScreen(draft: draft),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buyurtmani tasdiqlash'));
      await tester.pumpAndSettle();

      expect(find.text('Ismingizni to\'liq kiriting'), findsOneWidget);
      expect(find.text('Telefon raqami +998XXXXXXXXX formatida bo\'lsin'), findsOneWidget);
    });

    testWidgets('MyBookingsScreen shows login prompt when logged out and tabs when logged in', (tester) async {
      final prefs = PrefsStore(await SharedPreferences.getInstance());
      final mock = MockClient((_) async => http.Response(jsonEncode([]), 200));
      final api = ApiClient(baseUrl: 'http://localhost:8080', client: mock);
      final authCubit = AuthCubit(api, prefs);
      final bookingsCubit = BookingsCubit(api);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: bookingsCubit),
          ],
          child: MaterialApp(
            theme: AppTheme.build(),
            home: const MyBookingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Buyurtmalarni ko\'rish uchun tizimga kiring'), findsOneWidget);

      authCubit.emit(
        const AuthAuthenticated(
          AppUser(id: 1, fullName: 'Jasur', phone: '+998901234567', role: 'CLIENT'),
        ),
      );
      bookingsCubit.emit(const BookingsLoaded(active: [], past: []));
      await tester.pumpAndSettle();

      expect(find.text('Faol  0'), findsOneWidget);
      expect(find.text('Tarix  0'), findsOneWidget);
      expect(find.text('Faol buyurtmalar yo\'q'), findsOneWidget);

      await tester.tap(find.text('Tarix  0'));
      await tester.pumpAndSettle();
      expect(find.text('Tarixda buyurtmalar yo\'q'), findsOneWidget);
    });
  });
}
