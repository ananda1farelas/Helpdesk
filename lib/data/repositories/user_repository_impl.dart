import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource remoteDatasource;

  UserRepositoryImpl({required this.remoteDatasource});

  @override
  Stream<List<User>> getUsers() {
    return remoteDatasource.getUsers();
  }

  @override
  Future<User> getUserById(String id) async {
    return await remoteDatasource.getUserById(id);
  }

  @override
  Future<void> createUser(User user) async {
    await remoteDatasource.createUser(user as dynamic);
  }

  @override
  Future<void> updateUser(User user) async {
    await remoteDatasource.updateUser(user as dynamic);
  }

  @override
  Future<void> deleteUser(String id) async {
    await remoteDatasource.deleteUser(id);
  }
}