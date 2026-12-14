import 'package:flutter_test/flutter_test.dart';
import 'package:sartaroshgo/models/ai_suggestion.dart';
import 'package:sartaroshgo/models/barber.dart';
import 'package:sartaroshgo/models/booking.dart';
import 'package:sartaroshgo/models/slot.dart';

void main() {
  group('Models', () {
    test('BarberSummary parses null optional fields and computes initials', () {
      final barber = BarberSummary.fromJson({
        'id': 1,
        'name': 'Azizbek Tursunov',
        'salonName': 'Chorsu Classic',
        'district': 'Chorsu',
        'address': 'Zarqar ko\'chasi 14',
        'rating': 4.9,
        'reviewsCount': 124,
        'imageUrl': null,
        'experienceYears': 8,
        'startingPrice': null,
        'availableServices': [1, 2],
      });

      expect(barber.id, 1);
      expect(barber.initials, 'AT');
      expect(barber.imageUrl, isNull);
      expect(barber.startingPrice, isNull);
      expect(barber.availableServices, [1, 2]);
    });

    test('DaySlots parses slots and groups them by SlotPeriod', () {
      final day = DaySlots.fromJson({
        'barberId': 2,
        'date': '2026-12-10',
        'slotMinutes': 30,
        'requiredMinutes': 60,
        'slots': [
          {'time': '10:00', 'isAvailable': true, 'period': 'morning'},
          {'time': '14:30', 'isAvailable': false, 'period': 'afternoon'},
          {'time': '19:00', 'isAvailable': true, 'period': 'evening'},
        ],
      });

      expect(day.requiredMinutes, 60);
      expect(day.byPeriod(SlotPeriod.morning).length, 1);
      expect(day.byPeriod(SlotPeriod.afternoon).first.isAvailable, isFalse);
      expect(day.byPeriod(SlotPeriod.evening).first.time, '19:00');
    });

    test('Booking parses bookingId and lowercase status', () {
      final booking = Booking.fromJson({
        'bookingId': 55,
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
        'services': [
          {
            'id': 1,
            'title': 'Erkaklar sochi olish',
            'priceUzs': 80000,
            'durationMinutes': 40,
          },
        ],
        'appointmentDate': '2026-12-10',
        'slotTime': '14:00',
        'endTime': '14:40',
        'clientName': 'Jasur Karimov',
        'clientPhone': '+998901234567',
        'notes': null,
        'totalPrice': 80000,
        'totalDuration': 40,
        'status': 'confirmed',
        'canCancel': true,
        'canReview': false,
        'createdAt': '2026-12-06T12:00:00Z',
      });

      expect(booking.bookingId, 55);
      expect(booking.status, BookingStatus.confirmed);
      expect(booking.canCancel, isTrue);
      expect(booking.canReview, isFalse);
    });

    test('AiSuggestion round-trips to and from JSON', () {
      const suggestion = AiSuggestion(
        styleName: 'Low Taper Fade',
        description: 'Yuz shaklini muvozanatlaydi.',
        barberNote: 'Yonlari 2 mm fade',
        recommendedServices: ['Erkaklar sochi olish'],
      );

      final decoded = AiSuggestion.fromJson(suggestion.toJson());
      expect(decoded.styleName, 'Low Taper Fade');
      expect(decoded.barberNote, 'Yonlari 2 mm fade');
      expect(decoded.recommendedServices, ['Erkaklar sochi olish']);
    });
  });
}
