import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase.dart';
import '../models/user_model.dart';
import '../utils/phone_validator.dart';

class AuthService {
  final _client = SupabaseConfig.client;

  User? get currentUser => SupabaseConfig.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<AuthState> get authStateChanges => SupabaseConfig.auth.onAuthStateChange;

  Future<UserModel> register({
    required String name,
    required String phone,
    required String password,
    required String role,
    String? city,
  }) async {
    final email = PhoneValidator.toEmail(phone);
    final normalizedPhone = PhoneValidator.normalize(phone);

    final response = await SupabaseConfig.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Erreur lors de l\'inscription');
    }

    final userData = {
      'id': response.user!.id,
      'phone': normalizedPhone,
      'email': email,
      'name': name,
      'role': role,
      'city': city,
      'created_at': DateTime.now().toIso8601String(),
    };

    await _client.from('users').insert(userData);

    return UserModel.fromJson(userData);
  }

  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    final email = PhoneValidator.toEmail(phone);

    await SupabaseConfig.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return await getProfile();
  }

  Future<UserModel> getProfile() async {
    final userId = currentUser!.id;
    final data = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return UserModel.fromJson(data);
  }

  Future<void> updateProfile({String? name, String? city, String? avatarUrl}) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (city != null) updates['city'] = city;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    if (updates.isNotEmpty) {
      await _client
          .from('users')
          .update(updates)
          .eq('id', currentUser!.id);
    }
  }

  Future<void> logout() async {
    await SupabaseConfig.auth.signOut();
  }
}
