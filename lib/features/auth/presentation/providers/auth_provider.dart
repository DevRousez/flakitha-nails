import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/supabase_config.dart';

class AuthState {
  final bool isAuthenticated;
  final String? email;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.isAuthenticated = false,
    this.email,
    this.errorMessage,
    this.isLoading = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? email,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      email: email ?? this.email,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _checkInitialSession();
  }

  // Credenciales de respaldo local por si Supabase aún no está vinculado
  static const String fallbackOwnerEmail = 'dueña@flakithanails.com';
  static const String fallbackOwnerPassword = 'Flakitha2026!';

  void _checkInitialSession() {
    if (SupabaseConfig.isConfigured) {
      try {
        final currentSession = Supabase.instance.client.auth.currentSession;
        if (currentSession != null && currentSession.user.email != null) {
          state = AuthState(
            isAuthenticated: true,
            email: currentSession.user.email,
            isLoading: false,
          );
        }
      } catch (e) {
        debugPrint('Nota sesión inicial Supabase: $e');
      }
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final normalizedEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    // 1. Si Supabase está configurado, intentar autenticación real con Supabase Auth
    if (SupabaseConfig.isConfigured) {
      try {
        final authResponse = await Supabase.instance.client.auth.signInWithPassword(
          email: normalizedEmail,
          password: cleanPassword,
        );

        if (authResponse.user != null) {
          state = AuthState(
            isAuthenticated: true,
            email: authResponse.user!.email,
            isLoading: false,
          );
          return true;
        }
      } catch (e) {
        debugPrint('Supabase Auth error: $e');
        // Si falló en Supabase, verificar si introdujo las credenciales maestras de respaldo
        if (normalizedEmail == fallbackOwnerEmail && cleanPassword == fallbackOwnerPassword) {
          state = AuthState(
            isAuthenticated: true,
            email: normalizedEmail,
            isLoading: false,
          );
          return true;
        }

        String userFriendlyError = 'Credenciales incorrectas o usuario no registrado en Supabase.';
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('invalid login credentials')) {
          userFriendlyError = 'Correo o contraseña incorrectos en Supabase.';
        } else if (errorStr.contains('email not confirmed')) {
          userFriendlyError = 'El correo no ha sido confirmado aún en Supabase.';
        }

        state = state.copyWith(
          isLoading: false,
          errorMessage: userFriendlyError,
        );
        return false;
      }
    }

    // 2. Modo Offline / Respaldo local
    await Future.delayed(const Duration(milliseconds: 600));
    if (normalizedEmail == fallbackOwnerEmail && cleanPassword == fallbackOwnerPassword) {
      state = AuthState(
        isAuthenticated: true,
        email: normalizedEmail,
        isLoading: false,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Credenciales inválidas. Acceso restringido únicamente a la dueña.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    if (SupabaseConfig.isConfigured) {
      try {
        await Supabase.instance.client.auth.signOut();
      } catch (e) {
        debugPrint('Error signOut Supabase: $e');
      }
    }
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
