import 'package:flutter/material.dart';
import '../app_routes.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_card.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyurtma tasdiqlandi'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          const Icon(
            Icons.check_circle_outline,
            size: 56,
            color: AppColors.badgeGreen,
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Navbatingiz band qilindi!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 20),
          BookingCard(booking: booking),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.myBookings,
                (_) => false,
              );
            },
            child: const Text('Buyurtmalarimni ko\'rish'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.directory,
                (_) => false,
              );
            },
            child: const Text('Bosh sahifa'),
          ),
        ],
      ),
    );
  }
}
