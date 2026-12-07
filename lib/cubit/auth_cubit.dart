import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../data/prefs_store.dart';
import '../models/auth_models.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AppUser user;
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated([this.errorMessage]);
  final String? errorMessage;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._api, this._prefs) : super(const AuthInitial());

  final ApiClient _api;
  final PrefsStore _prefs;

  Future<void> checkSession() async {
    final token = _prefs.token;
    if (token == null || token.isEmpty) {
      emit(const AuthUnauthenticated());
      return;
    }

    _api.setToken(token);
    emit(const AuthLoading());
    try {
      final user = await _api.me();
      await _prefs.setSavedUser(user);
      if (!isClosed) emit(AuthAuthenticated(user));
    } on ApiException {
      await _prefs.clearAuth();
      _api.setToken(null);
      if (!isClosed) emit(const AuthUnauthenticated());
    }
  }

  Future<bool> login(String phone, String password) async {
    emit(const AuthLoading());
    try {
      final res = await _api.login(phone: phone, password: password);
      _api.setToken(res.accessToken);
      await _prefs.setToken(res.accessToken);
      await _prefs.setSavedUser(res.user);
      if (!isClosed) emit(AuthAuthenticated(res.user));
      return true;
    } on ApiException catch (e) {
      if (!isClosed) emit(AuthUnauthenticated(e.message));
      return false;
    }
  }

  Future<bool> register(String fullName, String phone, String password) async {
    emit(const AuthLoading());
    try {
      final res = await _api.register(
        fullName: fullName,
        phone: phone,
        password: password,
      );
      _api.setToken(res.accessToken);
      await _prefs.setToken(res.accessToken);
      await _prefs.setSavedUser(res.user);
      if (!isClosed) emit(AuthAuthenticated(res.user));
      return true;
    } on ApiException catch (e) {
      if (!isClosed) emit(AuthUnauthenticated(e.message));
      return false;
    }
  }

  Future<String?> updateName(String fullName) async {
    try {
      final updated = await _api.updateName(fullName);
      await _prefs.setSavedUser(updated);
      if (!isClosed) emit(AuthAuthenticated(updated));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _prefs.clearAuth();
    _api.setToken(null);
    if (!isClosed) emit(const AuthUnauthenticated());
  }

  Future<void> handleUnauthorized() async {
    await _prefs.clearAuth();
    _api.setToken(null);
    if (!isClosed) {
      emit(const AuthUnauthenticated('Sessiya tugadi, qayta kiring'));
    }
  }
}
