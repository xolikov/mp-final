import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color bg;
    late final Color fg;

    switch (status) {
      case BookingStatus.confirmed:
        label = 'TASDIQLANGAN';
        bg = AppColors.badgeBg;
        fg = AppColors.badgeGreen;
      case BookingStatus.completed:
        label = 'YAKUNLANGAN';
        bg = AppColors.surfaceMuted;
        fg = AppColors.ink;
      case BookingStatus.cancelled:
        label = 'BEKOR QILINGAN';
        bg = const Color(0xFFFDECEC);
        fg = AppColors.danger;
      case BookingStatus.unknown:
        label = 'NOMA\'LUM';
        bg = AppColors.surfaceMuted;
        fg = AppColors.mutedText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
