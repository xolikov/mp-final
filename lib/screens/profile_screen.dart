import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../data/ai_service.dart';
import '../data/api_client.dart';
import '../data/prefs_store.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _geminiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      _nameController.text = auth.user.fullName;
    }
    _urlController.text = context.read<ApiClient>().baseUrl;
    _geminiController.text =
        context.read<PrefsStore>().geminiApiKey ?? AiService.envApiKey;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _geminiController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!_nameFormKey.currentState!.validate()) return;
    final err =
        await context.read<AuthCubit>().updateName(_nameController.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Ism yangilandi')),
    );
  }

  Future<void> _saveSettings() async {
    final api = context.read<ApiClient>();
    final prefs = context.read<PrefsStore>();
    api.setBaseUrl(_urlController.text);
    await prefs.setBaseUrl(api.baseUrl);
    await prefs.setGeminiApiKey(_geminiController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sozlamalar saqlandi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil va sozlamalar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (auth is AuthAuthenticated) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.divider),
              ),
              child: Form(
                key: _nameFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      auth.user.phone,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Ism'),
                      validator: (val) {
                        if (val == null || val.trim().length < 3) {
                          return 'Kamida 3 ta harf kiriting';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _saveName,
                      child: const Text('Ismni saqlash'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              child: const Text('Tizimga kirish'),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'SOZLAMALAR',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: 'Backend URL',
                    hintText: 'http://10.0.2.2:8080',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _geminiController,
                  decoration: const InputDecoration(
                    labelText: 'Gemini API Key',
                    hintText: 'AIza...',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _saveSettings,
                  child: const Text('Sozlamalarni saqlash'),
                ),
              ],
            ),
          ),
          if (auth is AuthAuthenticated) ...[
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () async {
                await context.read<AuthCubit>().logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              child: const Text('Chiqish'),
            ),
          ],
        ],
      ),
    );
  }
}
