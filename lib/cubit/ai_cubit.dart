import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ai_service.dart';
import '../data/api_exception.dart';
import '../data/prefs_store.dart';
import '../models/ai_suggestion.dart';

sealed class AiState {
  const AiState();
}

final class AiIdle extends AiState {
  const AiIdle(this.saved);
  final AiSuggestion? saved;
}

final class AiLoading extends AiState {
  const AiLoading();
}

final class AiError extends AiState {
  const AiError(this.message);
  final String message;
}

final class AiLoaded extends AiState {
  const AiLoaded(this.suggestion);
  final AiSuggestion suggestion;
}

class AiCubit extends Cubit<AiState> {
  AiCubit(this._ai, this._prefs) : super(AiIdle(_prefs.savedAiSuggestion));

  final AiService _ai;
  final PrefsStore _prefs;

  Future<void> ask({
    required String apiKey,
    required String faceShape,
    required String hairType,
    String? extraNotes,
  }) async {
    emit(const AiLoading());
    try {
      final result = await _ai.recommendStyle(
        apiKey: apiKey,
        faceShape: faceShape,
        hairType: hairType,
        extraNotes: extraNotes,
      );
      await _prefs.setSavedAiSuggestion(result);
      if (!isClosed) emit(AiLoaded(result));
    } on ApiException catch (e) {
      if (!isClosed) emit(AiError(e.message));
    }
  }
}
