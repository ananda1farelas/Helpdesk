import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../domain/entities/user.dart' as domain;
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/supabase_client.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<domain.User?> signIn(String email, String password) async {
    final response = await _dataSource.signIn(email, password);
    if (response.user == null) return null;

    final profile = await _getProfile(response.user!.id);
    return profile;
  }

  @override
  Future<domain.User?> signUp(String email, String password, String fullName, String role) async {
    final response = await _dataSource.signUp(
      email,
      password,
      data: {
        'full_name': fullName,
        'role': role,
      },
    );
    if (response.user == null) return null;

    final profile = await _getProfile(response.user!.id);
    return profile;
  }

  @override
  Future<void> signOut() async {
    return await _dataSource.signOut();
  }

  @override
  supabase.User? get currentUser => _dataSource.currentUser;

  @override
  Stream<supabase.AuthState> get onAuthStateChange => _dataSource.onAuthStateChange;

  Future<UserModel?> _getProfile(String userId) async {
    final response = await SupabaseClientWrapper.from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(response);
  }
}