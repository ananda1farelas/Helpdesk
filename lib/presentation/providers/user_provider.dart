import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/user_remote_datasource_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/entities/user.dart';

final userRemoteDatasourceProvider = Provider((ref) => UserRemoteDatasourceImpl());

final userRepositoryProvider = Provider((ref) {
  final datasource = ref.watch(userRemoteDatasourceProvider);
  return UserRepositoryImpl(remoteDatasource: datasource);
});

final usersStreamProvider = StreamProvider<List<User>>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUsers();
});