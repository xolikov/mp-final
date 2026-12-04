import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_routes.dart';
import '../cubit/barber_detail_cubit.dart';
import '../data/api_client.dart';
import '../models/barber.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class BarberDetailScreen extends StatefulWidget {
  const BarberDetailScreen({super.key, required this.barberId});

  final int barberId;

  @override
  State<BarberDetailScreen> createState() => _BarberDetailScreenState();
}

class _BarberDetailScreenState extends State<BarberDetailScreen> {
  final Set<int> _selectedIds = {};
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          BarberDetailCubit(ctx.read<ApiClient>())..load(widget.barberId),
      child: BlocBuilder<BarberDetailCubit, BarberDetailState>(
        builder: (context, state) {
          if (state is BarberDetailLoading) {
            return Scaffold(
              appBar: AppBar(title: const Text('Sartarosh')),
              body: const LoadingView(),
            );
          }
          if (state is BarberDetailError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Sartarosh')),
              body: ErrorRetryView(
                message: state.message,
                onRetry: () =>
                    context.read<BarberDetailCubit>().load(widget.barberId),
              ),
            );
          }
          if (state is BarberDetailLoaded) {
            final barber = state.barber;
            final selectedServices = barber.services
                .where((s) => _selectedIds.contains(s.id))
                .toList();
            final draft = BookingDraft(
              barber: barber,
              services: selectedServices,
            );

            return Scaffold(
              appBar: AppBar(title: Text(barber.name)),
              body: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        _BarberHeader(barber: barber),
                        const Divider(),
                        Container(
                          color: AppColors.surface,
                          child: Row(
                            children: [
                              _SectionTab(
                                label: 'XIZMATLAR',
                                selected: _tabIndex == 0,
                                onTap: () => setState(() => _tabIndex = 0),
                              ),
                              _SectionTab(
                                label: 'SHARHLAR (${state.reviews.length})',
                                selected: _tabIndex == 1,
                                onTap: () => setState(() => _tabIndex = 1),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                        if (_tabIndex == 0)
                          _buildServices(barber.services)
                        else
                          _buildReviews(state.reviews),
                      ],
                    ),
                  ),
                  _BottomSummary(
                    draft: draft,
                    onContinue: selectedServices.isEmpty
                        ? null
                        : () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.slots,
                              arguments: draft,
                            );
                          },
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildServices(List<ServiceItem> services) {
    if (services.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyView(message: 'Hozircha xizmatlar qo\'shilmagan'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'XIZMATLAR',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedText,
                  letterSpacing: 0.9,
                ),
              ),
              Text(
                'Narxlar qat\'iy',
                style: TextStyle(fontSize: 13, color: AppColors.mutedText),
              ),
            ],
          ),
        ),
        for (final item in services) ...[
          InkWell(
            onTap: () {
              setState(() {
                if (_selectedIds.contains(item.id)) {
                  _selectedIds.remove(item.id);
                } else {
                  _selectedIds.add(item.id);
                }
              });
            },
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _selectedIds.contains(item.id)
                          ? AppColors.ink
                          : AppColors.surface,
                      border: Border.all(color: AppColors.ink, width: 1.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: _selectedIds.contains(item.id)
                        ? const Icon(Icons.check,
                            size: 16, color: AppColors.surface)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.durationMinutes} daq',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatUzs(item.priceUzs),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
        ],
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'To\'lov sartaroshxonada (naqd yoki karta)',
            style: TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
        ),
      ],
    );
  }

  Widget _buildReviews(List<Review> reviews) {
    if (reviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyView(
          message: 'Hali sharhlar yo\'q',
          icon: Icons.rate_review_outlined,
        ),
      );
    }

    return Column(
      children: [
        for (final review in reviews) ...[
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      review.authorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 15, color: AppColors.ink),
                        const SizedBox(width: 4),
                        Text(
                          '${review.rating}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                if (review.comment != null && review.comment!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    review.comment!,
                    style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
        ],
      ],
    );
  }
}

class _BarberHeader extends StatelessWidget {
  const _BarberHeader({required this.barber});

  final BarberDetail barber;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 72,
      height: 72,
      color: AppColors.surfaceMuted,
      alignment: Alignment.center,
      child: Text(
        barber.initials,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
    );

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              barber.imageUrl == null || barber.imageUrl!.isEmpty
                  ? fallback
                  : Image.network(
                      barber.imageUrl!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                    ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barber.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${barber.salonName} · ${barber.experienceYears} yillik tajriba',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 15, color: AppColors.ink),
                        const SizedBox(width: 4),
                        Text(
                          barber.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${barber.reviewsCount} sharh)',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppColors.mutedText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${barber.district}, ${barber.address}',
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.access_time,
                  size: 16, color: AppColors.mutedText),
              const SizedBox(width: 8),
              Text(
                'Har kuni ${barber.workStart}–${barber.workEnd}',
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
            ],
          ),
          if (barber.bio != null && barber.bio!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              barber.bio!,
              style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
            ),
          ],
          if (barber.phone != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                launchUrl(Uri.parse('tel:${barber.phone}'));
              },
              icon: const Icon(Icons.phone_outlined, size: 16),
              label: Text(barber.phone!),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.pinkPrimary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.ink : AppColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSummary extends StatelessWidget {
  const _BottomSummary({
    required this.draft,
    required this.onContinue,
  });

  final BookingDraft draft;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'JAMI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                  Text(
                    formatUzs(draft.totalPrice),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${draft.services.length} xizmat · ${draft.totalDuration} daq',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 160,
              child: ElevatedButton(
                onPressed: onContinue,
                child: const Text('Vaqtni tanlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
