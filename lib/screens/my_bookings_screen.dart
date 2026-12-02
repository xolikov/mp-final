import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/bookings_cubit.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../widgets/app_navbar.dart';
import '../widgets/booking_card.dart';
import '../widgets/state_views.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<BookingsCubit>().load();
    }
  }

  Future<void> _confirmCancel(Booking booking) async {
    final cubit = context.read<BookingsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buyurtmani bekor qilish'),
        content: Text(
          '${booking.barber.name} bilan ${booking.slotTime} dagi navbat bekor qilinsinmi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Yo\'q'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ha, bekor qilish'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final err = await cubit.cancel(booking.bookingId);
      if (err != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  Future<void> _showReviewDialog(Booking booking) async {
    final cubit = context.read<BookingsCubit>();
    final commentController = TextEditingController();
    var rating = 5;

    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Baho qo\'yish'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setDialogState(() => rating = i),
                      icon: Icon(
                        i <= rating ? Icons.star : Icons.star_border,
                        color: AppColors.pinkPrimary,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: commentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Izoh qoldiring (ixtiyoriy)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Bekor qilish'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yuborish'),
            ),
          ],
        ),
      ),
    );

    final comment = commentController.text.trim();
    commentController.dispose();

    if (sent == true) {
      final err = await cubit.review(
        booking.bookingId,
        rating,
        comment.isEmpty ? null : comment,
      );
      if (err != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;

    return Scaffold(
      appBar: const AppNavbar(activeTab: 1),
      body: auth is! AuthAuthenticated
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Buyurtmalarni ko\'rish uchun tizimga kiring',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.login),
                      child: const Text('Kirish'),
                    ),
                  ],
                ),
              ),
            )
          : BlocBuilder<BookingsCubit, BookingsState>(
              builder: (context, state) {
                if (state is BookingsLoading) {
                  return const LoadingView(
                      message: 'Buyurtmalar yuklanmoqda...');
                }
                if (state is BookingsError) {
                  return ErrorRetryView(
                    message: state.message,
                    onRetry: () => context.read<BookingsCubit>().load(),
                  );
                }
                if (state is BookingsLoaded) {
                  final list = _tabIndex == 0 ? state.active : state.past;

                  return Column(
                    children: [
                      Container(
                        color: AppColors.surface,
                        child: Row(
                          children: [
                            _TabButton(
                              label: 'Faol',
                              count: state.active.length,
                              selected: _tabIndex == 0,
                              onTap: () => setState(() => _tabIndex = 0),
                            ),
                            _TabButton(
                              label: 'Tarix',
                              count: state.past.length,
                              selected: _tabIndex == 1,
                              onTap: () => setState(() => _tabIndex = 1),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () =>
                              context.read<BookingsCubit>().load(),
                          child: list.isEmpty
                              ? ListView(
                                  padding: const EdgeInsets.all(16),
                                  children: [
                                    const SizedBox(height: 48),
                                    EmptyView(
                                      message: _tabIndex == 0
                                          ? 'Faol buyurtmalar yo\'q'
                                          : 'Tarixda buyurtmalar yo\'q',
                                      icon: Icons.calendar_today_outlined,
                                    ),
                                    const SizedBox(height: 16),
                                    OutlinedButton(
                                      onPressed: () =>
                                          Navigator.pushReplacementNamed(
                                        context,
                                        AppRoutes.directory,
                                      ),
                                      child: const Text('Yangi buyurtma'),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: list.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == list.length) {
                                      return OutlinedButton(
                                        onPressed: () =>
                                            Navigator.pushReplacementNamed(
                                          context,
                                          AppRoutes.directory,
                                        ),
                                        child: const Text('Yangi buyurtma'),
                                      );
                                    }
                                    final item = list[index];
                                    return BookingCard(
                                      booking: item,
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.bookingDetail,
                                          arguments: item,
                                        );
                                      },
                                      onCall: item.barber.phone == null
                                          ? null
                                          : () => launchUrl(
                                                Uri.parse(
                                                    'tel:${item.barber.phone}'),
                                              ),
                                      onCancel: item.canCancel
                                          ? () => _confirmCancel(item)
                                          : null,
                                      onReview: item.canReview
                                          ? () => _showReviewDialog(item)
                                          : null,
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.pinkPrimary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            '$label  $count',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.ink : AppColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}
