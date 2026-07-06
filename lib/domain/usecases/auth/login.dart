import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/usecases/usecase.dart';

class Login implements UseCase<User?, LoginParams> {
  final AuthRepository repository;

  Login(this.repository);

  @override
  Future<User?> call(LoginParams params) async {
    return await repository.signIn(params.email, params.password);
  }
}

class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}