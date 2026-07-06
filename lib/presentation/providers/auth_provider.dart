import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

final authStateProvider = StreamProvider<User?>((ref) {
  return supabase.auth.onAuthStateChange.map((event) => event.session?.user);
});

// ⭐ GANTI JADI STREAM PROVIDER — auto update pas auth berubah
final currentUserProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return Stream.fromFuture(
        supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
      );
    },
    loading: () => Stream.value(null),
    error: (_, _) => Stream.value(null),
  );
});

final userRoleProvider = Provider<AsyncValue<String?>>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.whenData((data) => data?['role'] as String?);
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier() : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String email, String password, String fullName, String role) async {
    state = const AsyncValue.loading();
    try {
      await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    // ⭐ INVALIDATE currentUserProvider biar gak nyimpen data lama
    // TAPI: AuthNotifier gak punya access ke ref...
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier();
});