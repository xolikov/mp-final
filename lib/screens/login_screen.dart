import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../data/api_client.dart';
import '../data/prefs_store.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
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
    final ok = await context.read<AuthCubit>().login(
          _phoneController.text.trim(),
          _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.directory);
    }
  }

  Future<void> _editServerUrl() async {
    final api = context.read<ApiClient>();
    final prefs = context.read<PrefsStore>();
    final controller = TextEditingController(text: api.baseUrl);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Server manzili'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'http://10.0.2.2:8080',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null) {
      api.setBaseUrl(saved);
      await prefs.setBaseUrl(api.baseUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kirish'),
        actions: [
          IconButton(
            tooltip: 'Server sozlamasi',
            onPressed: _editServerUrl,
            icon: const Icon(Icons.settings_ethernet),
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final loading = state is AuthLoading;
          final errorMsg =
              state is AuthUnauthenticated ? state.errorMessage : null;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 12),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                  children: [
                    TextSpan(text: 'Sartarosh'),
                    TextSpan(
                      text: 'Go',
                      style: TextStyle(color: AppColors.pinkPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sartaroshga 60 soniyada navbat oling',
                style: TextStyle(fontSize: 14, color: AppColors.mutedText),
              ),
              const SizedBox(height: 24),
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
                        if (val == null || val.trim().isEmpty) {
                          return 'Telefon raqamini kiriting';
                        }
                        if (!_isValidUzPhone(val)) {
                          return '9 ta raqam kiriting (masalan 90 123 45 67)';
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
                        if (val == null || val.isEmpty) {
                          return 'Parolni kiriting';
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
                          : const Text('Kirish'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: loading
                          ? null
                          : () => Navigator.pushNamed(context, AppRoutes.register),
                      child: const Text('Ro\'yxatdan o\'tish'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.directory,
                      ),
                      child: const Text(
                        'Mehmon sifatida sartaroshlarni ko\'rish',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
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
