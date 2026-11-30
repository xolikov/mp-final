import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onCall,
    this.onCancel,
    this.onReview,
  });

  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onCancel;
  final VoidCallback? onReview;

  String _formatDate(DateTime dt) {
    const months = [
      'Yanvar',
      'Fevral',
      'Mart',
      'Aprel',
      'May',
      'Iyun',
      'Iyul',
      'Avgust',
      'Sentabr',
      'Oktabr',
      'Noyabr',
      'Dekabr',
    ];
    return '${dt.day} ${months[dt.month - 1]}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final serviceNames = booking.services.map((s) => s.title).join(', ');
    final isConfirmed = booking.status == BookingStatus.confirmed;

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(
            color: isConfirmed ? AppColors.ink : AppColors.divider,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.slotTime,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(booking.appointmentDate),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: booking.status),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 16, color: AppColors.mutedText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${booking.barber.name} · ${booking.barber.salonName}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.mutedText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          booking.barber.address,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: AppColors.mutedText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$serviceNames · ${booking.totalDuration} daq',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jami',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatUzs(booking.totalPrice),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'To\'lov sartaroshxonada (naqd yoki karta)',
                    style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                  ),
                  if (booking.barber.phone != null ||
                      booking.canCancel ||
                      booking.canReview) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (booking.barber.phone != null && onCall != null)
                          SizedBox(
                            height: 36,
                            child: OutlinedButton.icon(
                              onPressed: onCall,
                              icon: const Icon(Icons.phone_outlined, size: 16),
                              label: const Text('Qo\'ng\'iroq'),
                            ),
                          ),
                        if (booking.canCancel && onCancel != null)
                          TextButton(
                            onPressed: onCancel,
                            child: const Text(
                              'Bekor qilish',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        if (booking.canReview && onReview != null)
                          SizedBox(
                            height: 36,
                            child: ElevatedButton(
                              onPressed: onReview,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              child: const Text('Baho berish'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
