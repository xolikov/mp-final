import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/barbers_cubit.dart';
import '../theme/app_theme.dart';
import '../widgets/app_navbar.dart';
import '../widgets/barber_card.dart';
import '../widgets/state_views.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<BarbersCubit>().load(restoreSavedDistrict: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<BarbersCubit>().search(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppNavbar(activeTab: 0),
      body: BlocBuilder<BarbersCubit, BarbersState>(
        builder: (context, state) {
          if (state is BarbersLoading) {
            return const LoadingView(message: 'Sartaroshlar yuklanmoqda...');
          }
          if (state is BarbersError) {
            return ErrorRetryView(
              message: state.message,
              onRetry: () => context.read<BarbersCubit>().load(),
            );
          }
          if (state is BarbersLoaded) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: const InputDecoration(
                            hintText: 'Usta yoki salon nomi',
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        initialValue: state.sort,
                        tooltip: 'Saralash',
                        onSelected: (value) =>
                            context.read<BarbersCubit>().setSort(value),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'rating',
                            child: Text('Reyting bo\'yicha'),
                          ),
                          PopupMenuItem(
                            value: 'reviews',
                            child: Text('Sharhlar soni'),
                          ),
                          PopupMenuItem(
                            value: 'price',
                            child: Text('Arzon narxlar'),
                          ),
                          PopupMenuItem(
                            value: 'name',
                            child: Text('Ism bo\'yicha'),
                          ),
                        ],
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(Icons.sort, color: AppColors.ink),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _DistrictChip(
                        label: 'Hammasi',
                        selected: state.selectedDistrict == null,
                        onTap: () =>
                            context.read<BarbersCubit>().selectDistrict(null),
                      ),
                      for (final d in state.districts) ...[
                        const SizedBox(width: 8),
                        _DistrictChip(
                          label: d,
                          selected: state.selectedDistrict == d,
                          onTap: () =>
                              context.read<BarbersCubit>().selectDistrict(d),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'YAQIN ATROFDA',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                          letterSpacing: 0.9,
                        ),
                      ),
                      Text(
                        '${state.barbers.length} ta usta',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.barbers.isEmpty
                      ? const EmptyView(
                          message: 'Mos keladigan sartarosh topilmadi',
                          icon: Icons.content_cut,
                        )
                      : RefreshIndicator(
                          onRefresh: () => context.read<BarbersCubit>().load(),
                          child: ListView.separated(
                            itemCount: state.barbers.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (context, index) {
                              final barber = state.barbers[index];
                              return BarberCard(
                                barber: barber,
                                onSelect: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.barberDetail,
                                    arguments: barber.id,
                                  );
                                },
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

class _DistrictChip extends StatelessWidget {
  const _DistrictChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? AppColors.surface : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
