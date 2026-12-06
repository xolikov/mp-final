import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/ai_cubit.dart';
import '../data/ai_service.dart';
import '../data/prefs_store.dart';
import '../models/ai_suggestion.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class AiAdvisorScreen extends StatefulWidget {
  const AiAdvisorScreen({super.key});

  @override
  State<AiAdvisorScreen> createState() => _AiAdvisorScreenState();
}

class _AiAdvisorScreenState extends State<AiAdvisorScreen> {
  static const _faceShapes = ['Oval', 'Kvadrat', 'Dumaloq', 'Cho\'zinchoq'];
  static const _hairTypes = ['To\'g\'ri', 'To\'lqinli', 'Jingalak', 'Qalin'];

  String _faceShape = _faceShapes.first;
  String _hairType = _hairTypes.first;
  final _extraController = TextEditingController();
  final _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _keyController.text =
        context.read<PrefsStore>().geminiApiKey ?? AiService.envApiKey;
  }

  @override
  void dispose() {
    _extraController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _askAi() async {
    final key = _keyController.text.trim();
    await context.read<PrefsStore>().setGeminiApiKey(key);
    if (!mounted) return;
    context.read<AiCubit>().ask(
          apiKey: key,
          faceShape: _faceShape,
          hairType: _hairType,
          extraNotes: _extraController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Soch Maslahatchisi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'YUZ SHAKLI',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final shape in _faceShapes)
                ChoiceChip(
                  label: Text(shape),
                  selected: _faceShape == shape,
                  onSelected: (_) => setState(() => _faceShape = shape),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'SOCH TURI',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in _hairTypes)
                ChoiceChip(
                  label: Text(type),
                  selected: _hairType == type,
                  onSelected: (_) => setState(() => _hairType = type),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _extraController,
            decoration: const InputDecoration(
              labelText: 'Qo\'shimcha istak (ixtiyoriy)',
              hintText: 'Masalan: kalta va parvarishi oson',
            ),
          ),
          const SizedBox(height: 12),
          if ((_keyController.text).trim().isEmpty) ...[
            TextField(
              controller: _keyController,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                hintText: 'AIza...',
              ),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton(
            onPressed: _askAi,
            child: const Text('AI dan maslahat olish'),
          ),
          const SizedBox(height: 20),
          BlocBuilder<AiCubit, AiState>(
            builder: (context, state) {
              if (state is AiLoading) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingView(message: 'AI o\'ylayapti...'),
                );
              }
              if (state is AiError) {
                return ErrorRetryView(
                  message: state.message,
                  onRetry: _askAi,
                );
              }
              if (state is AiLoaded) {
                return _SuggestionCard(suggestion: state.suggestion);
              }
              if (state is AiIdle && state.saved != null) {
                return _SuggestionCard(
                  suggestion: state.saved!,
                  titlePrefix: 'Oxirgi saqlangan tavsiya',
                );
              }
              return const EmptyView(
                message: 'Yuz shakli va soch turini tanlab AI dan so\'rang',
                icon: Icons.auto_awesome_outlined,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    this.titlePrefix,
  });

  final AiSuggestion suggestion;
  final String? titlePrefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.ink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titlePrefix != null) ...[
            Text(
              titlePrefix!,
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            suggestion.styleName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            suggestion.description,
            style: const TextStyle(fontSize: 14, color: AppColors.ink),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sartaroshga izoh:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            suggestion.barberNote,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.pinkPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (suggestion.recommendedServices.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final s in suggestion.recommendedServices)
                  Chip(label: Text(s)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
