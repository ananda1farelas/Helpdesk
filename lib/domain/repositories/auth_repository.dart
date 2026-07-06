import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> signIn(String email, String password);
  Future<User?> signUp(String email, String password, String fullName, String role);
  Future<void> signOut();
  supabase.User? get currentUser;
  Stream<supabase.AuthState> get onAuthStateChange;
}