import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/usecases/usecase.dart';

class Register implements UseCase<User?, RegisterParams> {
  final AuthRepository repository;

  Register(this.repository);

  @override
  Future<User?> call(RegisterParams params) async {
    return await repository.signUp(
      params.email,
      params.password,
      params.fullName,
      params.role,
    );
  }
}

class RegisterParams {
  final String email;
  final String password;
  final String fullName;
  final String role;

  RegisterParams({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
  });
}