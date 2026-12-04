import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/checkout_cubit.dart';
import '../data/api_client.dart';
import '../data/prefs_store.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  late final CheckoutCubit _checkoutCubit;

  @override
  void initState() {
    super.initState();
    _checkoutCubit = CheckoutCubit(context.read<ApiClient>());
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      _nameController.text = authState.user.fullName;
      var phone = authState.user.phone;
      if (phone.startsWith('+998')) {
        phone = phone.substring(4);
      }
      _phoneController.text = phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _checkoutCubit.close();
    super.dispose();
  }

  bool _isValidUzPhone(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 9) return true;
    if (digits.length == 12 && digits.startsWith('998')) return true;
    return false;
  }

  void _applyAiNote() {
    final saved = context.read<PrefsStore>().savedAiSuggestion;
    if (saved == null || saved.barberNote.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saqlangan AI tavsiya yo\'q')),
      );
      return;
    }
    setState(() {
      _notesController.text = saved.barberNote;
    });
  }

  void _submit() {
    final auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) {
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final rawNotes = _notesController.text.trim();
    _checkoutCubit.submit(
      barberId: widget.draft.barber.id,
      serviceIds: widget.draft.services.map((s) => s.id).toSet().toList(),
      date: widget.draft.date!,
      slotTime: widget.draft.slotTime!,
      clientName: _nameController.text.trim(),
      clientPhone: _phoneController.text.trim(),
      notes: rawNotes.isEmpty ? null : rawNotes,
    );
  }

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
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final date = draft.date ?? DateTime.now();

    return BlocProvider.value(
      value: _checkoutCubit,
      child: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (context, state) {
          if (state is CheckoutSuccess) {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.bookingSuccess,
              arguments: state.booking,
            );
          } else if (state is CheckoutConflict) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.pop(context, true);
          } else if (state is CheckoutError && state.fieldErrors.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final submitting = state is CheckoutSubmitting;
          final fieldErrors = state is CheckoutError
              ? state.fieldErrors
              : const <String, String>{};
          final isLoggedIn =
              context.watch<AuthCubit>().state is AuthAuthenticated;

          return Scaffold(
            appBar: AppBar(title: const Text('Mijoz ma\'lumotlari')),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (!isLoggedIn) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.pinkPrimary),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Buyurtma berish uchun tizimga kiring',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(
                                    context, AppRoutes.login),
                                child: const Text('Kirish'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ISM',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: 'Jasur Karimov',
                                errorText: fieldErrors['clientName'],
                              ),
                              validator: (val) {
                                if (val == null || val.trim().length < 3) {
                                  return 'Ismingizni to\'liq kiriting';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'TELEFON RAQAMI',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                hintText: '90 123 45 67',
                                prefixText: '+998 ',
                                helperText: '9 ta raqam, masalan 90 123 45 67',
                                errorText: fieldErrors['clientPhone'],
                              ),
                              validator: (val) {
                                if (val == null || !_isValidUzPhone(val)) {
                                  return 'Telefon raqami +998XXXXXXXXX formatida bo\'lsin';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'IZOH',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _applyAiNote,
                                  child: const Text('AI tavsiyani qo\'yish'),
                                ),
                              ],
                            ),
                            TextFormField(
                              controller: _notesController,
                              maxLines: 3,
                              maxLength: 500,
                              decoration: const InputDecoration(
                                hintText: 'Masalan: yonlari 2 mm fade',
                                helperText: 'Ixtiyoriy',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'BUYURTMA',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${draft.barber.name} · ${draft.barber.salonName}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_formatDate(date)} · ${draft.slotTime ?? ''}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 12),
                            for (final s in draft.services) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text(s.title)),
                                  Text(formatUzs(s.priceUzs)),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Davomiyligi',
                                  style: TextStyle(color: AppColors.mutedText),
                                ),
                                Text(
                                  '${draft.totalDuration} daq',
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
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
                                  formatUzs(draft.totalPrice),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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
                                formatUzs(draft.totalPrice),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Text(
                                'Naqd yoki karta',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 190,
                          child: ElevatedButton(
                            onPressed: submitting ? null : _submit,
                            child: submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.surface,
                                    ),
                                  )
                                : const Text('Buyurtmani tasdiqlash'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
