import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidUzPhone(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 9) return true;
    if (digits.length == 12 && digits.startsWith('998')) return true;
    return false;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<AuthCubit>().register(
          _nameController.text.trim(),
          _phoneController.text.trim(),
          _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.directory,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ro\'yxatdan o\'tish')),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final loading = state is AuthLoading;
          final errorMsg =
              state is AuthUnauthenticated ? state.errorMessage : null;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  color: const Color(0xFFFDECEC),
                  child: Text(
                    errorMsg,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ISM VA FAMILIYA',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration:
                          const InputDecoration(hintText: 'Jasur Karimov'),
                      validator: (val) {
                        if (val == null || val.trim().length < 3) {
                          return 'Ismingizni to\'liq kiriting (kamida 3 harf)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'TELEFON RAQAMI',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '90 123 45 67',
                        prefixText: '+998 ',
                      ),
                      validator: (val) {
                        if (val == null || !_isValidUzPhone(val)) {
                          return 'Telefon raqami +998XXXXXXXXX formatida bo\'lsin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'PAROL',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Kamida 6 ta belgi',
                      ),
                      validator: (val) {
                        if (val == null || val.length < 6) {
                          return 'Parol kamida 6 ta belgidan iborat bo\'lsin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: loading ? null : _submit,
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Text('Hisob yaratish'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
