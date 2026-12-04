import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_card.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Buyurtma #${booking.bookingId}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BookingCard(
            booking: booking,
            onCall: booking.barber.phone == null
                ? null
                : () => launchUrl(Uri.parse('tel:${booking.barber.phone}')),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MIJOZ MA\'LUMOTLARI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Ism: ${booking.clientName}'),
                const SizedBox(height: 4),
                Text('Telefon: ${booking.clientPhone}'),
                const SizedBox(height: 4),
                Text('Vaqt oralig\'i: ${booking.slotTime} - ${booking.endTime}'),
                if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Izoh: ${booking.notes}'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
