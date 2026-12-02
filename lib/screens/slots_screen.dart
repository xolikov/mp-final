import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/slots_cubit.dart';
import '../data/api_client.dart';
import '../models/booking.dart';
import '../models/slot.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  late final List<DateTime> _days;
  late DateTime _selectedDate;
  String? _selectedSlot;
  late final SlotsCubit _slotsCubit;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _days = List.generate(31, (i) => today.add(Duration(days: i)));
    _selectedDate = _days.first;
    _slotsCubit = SlotsCubit(context.read<ApiClient>());
    _loadSlots();
  }

  @override
  void dispose() {
    _slotsCubit.close();
    super.dispose();
  }

  void _loadSlots() {
    final ids = widget.draft.services.map((s) => s.id).toList();
    _slotsCubit.load(widget.draft.barber.id, _selectedDate, ids);
  }

  String _dayHeader(int index, DateTime dt) {
    if (index == 0) return 'BUGUN';
    if (index == 1) return 'ERTAGA';
    const names = ['DUSH', 'SESH', 'CHOR', 'PAY', 'JU', 'SHA', 'YAK'];
    return names[dt.weekday - 1];
  }

  String _dayShort(DateTime dt) {
    const months = [
      'Yan',
      'Fev',
      'Mar',
      'Apr',
      'May',
      'Iyn',
      'Iyl',
      'Avg',
      'Sen',
      'Okt',
      'Noy',
      'Dek',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final serviceSummary = widget.draft.services.map((s) => s.title).join(', ');

    return BlocProvider.value(
      value: _slotsCubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Sana va vaqt')),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                '${widget.draft.barber.name} · $serviceSummary',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 13, color: AppColors.mutedText),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Text(
                      'KUN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedText,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 62,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _days.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final day = _days[index];
                        final selected = day == _selectedDate;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedDate = day;
                              _selectedSlot = null;
                            });
                            _loadSlots();
                          },
                          child: Container(
                            width: 68,
                            decoration: BoxDecoration(
                              color:
                                  selected ? AppColors.ink : AppColors.surface,
                              border: Border.all(
                                color: selected
                                    ? AppColors.ink
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _dayHeader(index, day),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? const Color(0xFFA3A3A3)
                                        : AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _dayShort(day),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? AppColors.surface
                                        : AppColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<SlotsCubit, SlotsState>(
                    builder: (context, state) {
                      if (state is SlotsLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(40),
                          child: LoadingView(message: 'Bo\'sh vaqtlar...'),
                        );
                      }
                      if (state is SlotsError) {
                        return Padding(
                          padding: const EdgeInsets.all(24),
                          child: ErrorRetryView(
                            message: state.message,
                            onRetry: _loadSlots,
                          ),
                        );
                      }
                      if (state is SlotsLoaded) {
                        final daySlots = state.daySlots;
                        final morning = daySlots.byPeriod(SlotPeriod.morning);
                        final afternoon =
                            daySlots.byPeriod(SlotPeriod.afternoon);
                        final evening = daySlots.byPeriod(SlotPeriod.evening);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (morning.isNotEmpty)
                              _SlotSection(
                                title: 'ERTALAB',
                                slots: morning,
                                selectedSlot: _selectedSlot,
                                onSelect: (t) =>
                                    setState(() => _selectedSlot = t),
                              ),
                            if (afternoon.isNotEmpty)
                              _SlotSection(
                                title: 'KUNDUZI',
                                slots: afternoon,
                                selectedSlot: _selectedSlot,
                                onSelect: (t) =>
                                    setState(() => _selectedSlot = t),
                              ),
                            if (evening.isNotEmpty)
                              _SlotSection(
                                title: 'KECHQURUN',
                                slots: evening,
                                selectedSlot: _selectedSlot,
                                onSelect: (t) =>
                                    setState(() => _selectedSlot = t),
                              ),
                            const SizedBox(height: 24),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
            Container(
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
                            formatUzs(widget.draft.totalPrice),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _selectedSlot == null
                                ? '${_dayShort(_selectedDate)} · Vaqt tanlang'
                                : '${_dayShort(_selectedDate)} · $_selectedSlot',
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
                        onPressed: _selectedSlot == null
                            ? null
                            : () async {
                                final shouldRefresh =
                                    await Navigator.pushNamed(
                                  context,
                                  AppRoutes.checkout,
                                  arguments: widget.draft.copyWith(
                                    date: _selectedDate,
                                    slotTime: _selectedSlot,
                                  ),
                                );
                                if (shouldRefresh == true && mounted) {
                                  setState(() => _selectedSlot = null);
                                  _loadSlots();
                                }
                              },
                        child: const Text('Davom etish'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotSection extends StatelessWidget {
  const _SlotSection({
    required this.title,
    required this.slots,
    required this.selectedSlot,
    required this.onSelect,
  });

  final String title;
  final List<TimeSlot> slots;
  final String? selectedSlot;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.9,
            ),
            itemCount: slots.length,
            itemBuilder: (context, index) {
              final slot = slots[index];
              final isSelected = slot.time == selectedSlot;
              final available = slot.isAvailable;

              Color bgColor = AppColors.surface;
              Color textColor = AppColors.ink;
              Border? border = Border.all(color: AppColors.border);

              if (!available) {
                bgColor = AppColors.surfaceMuted;
                textColor = AppColors.disabledText;
                border = null;
              } else if (isSelected) {
                bgColor = AppColors.pinkPrimary;
                textColor = AppColors.surface;
                border = null;
              }

              return InkWell(
                onTap: available ? () => onSelect(slot.time) : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    border: border,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    slot.time,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                      decoration: available ? null : TextDecoration.lineThrough,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
