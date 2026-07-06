import '../../repositories/auth_repository.dart';
import '../../../core/usecases/usecase.dart';

class Logout implements UseCase<void, NoParams> {
  final AuthRepository repository;

  Logout(this.repository);

  @override
  Future<void> call(NoParams params) async {
    return await repository.signOut();
  }
}