import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/constants.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Registrar novo usuário - SIMPLIFICADO
  Future<void> register(String email, String password) async {
    try {
      print('🚀 Tentando registrar: $email');
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
      );
      print('✅ Registro response: ${response.user?.email}');
    } catch (e) {
      print('❌ Erro no registro: $e');
      rethrow;
    }
  }

  // Login - SIMPLIFICADO
  Future<void> login(String email, String password) async {
    try {
      print('🚀 Tentando login: $email');
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );
      print('✅ Login response: ${response.user?.email}');
    } catch (e) {
      print('❌ Erro no login: $e');
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
      print('🔓 Logout realizado');
    } catch (e) {
      print('❌ Erro no logout: $e');
      rethrow;
    }
  }

  // Verificar se usuário está logado
  bool get isLoggedIn => currentUser != null;
}
