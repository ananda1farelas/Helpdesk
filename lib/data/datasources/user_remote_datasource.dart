import '../models/user_model.dart';

abstract class UserRemoteDatasource {
  Stream<List<UserModel>> getUsers();
  Future<UserModel> getUserById(String id);
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);
  Future<void> deleteUser(String id);
}