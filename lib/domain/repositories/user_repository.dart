import '../entities/user.dart';

abstract class UserRepository {
  Stream<List<User>> getUsers();
  Future<User> getUserById(String id);
  Future<void> createUser(User user);
  Future<void> updateUser(User user);
  Future<void> deleteUser(String id);
}