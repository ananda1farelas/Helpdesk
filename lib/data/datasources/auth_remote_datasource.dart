import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';

class AuthRemoteDataSource {
  Future<AuthResponse> signIn(String email, String password) async {
    return await SupabaseClientWrapper.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(String email, String password, {Map<String, dynamic>? data}) async {
    return await SupabaseClientWrapper.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  Future<void> signOut() async {
    return await SupabaseClientWrapper.auth.signOut();
  }

  User? get currentUser => SupabaseClientWrapper.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => SupabaseClientWrapper.auth.onAuthStateChange;
}