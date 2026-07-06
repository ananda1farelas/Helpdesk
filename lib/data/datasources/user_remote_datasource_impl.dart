import 'package:supabase_flutter/supabase_flutter.dart';
import 'user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRemoteDatasourceImpl implements UserRemoteDatasource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Stream<List<UserModel>> getUsers() {
    return _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => UserModel.fromJson(json)).toList());
  }

  @override
  Future<UserModel> getUserById(String id) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('id', id)
        .single();
    return UserModel.fromJson(response);
  }

  @override
  Future<void> createUser(UserModel user) async {
    await _supabase.from('users').insert(user.toJson());
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _supabase
        .from('users')
        .update(user.toJson())
        .eq('id', user.id);
  }

  @override
  Future<void> deleteUser(String id) async {
    await _supabase.from('users').delete().eq('id', id);
  }
}